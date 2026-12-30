import '../../../../core/data/data_change_event.dart';
import '../../../../core/data/fieldquote_store.dart';
import '../../../schedule/data/models/job_checklist_item_dto.dart';
import '../../../schedule/data/models/job_dto.dart';
import '../../../schedule/domain/entities/job_entity.dart';
import '../../../schedule/domain/entities/job_status.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_line_item_entity.dart';
import '../../domain/entities/quote_status.dart';
import '../../domain/errors/quotes_error.dart';
import '../../domain/repositories/quotes_repository.dart';
import '../../domain/usecases/calculate_quote_totals_usecase.dart';
import '../../domain/usecases/transition_quote_status_usecase.dart';
import '../models/quote_dto.dart';
import '../models/quote_line_item_dto.dart';

/// In-memory reactive [QuotesRepository] backed by [FieldQuoteStore].
final class LocalQuotesRepository implements QuotesRepository {
  LocalQuotesRepository({
    required this._store,
    this._calculator = const CalculateQuoteTotalsUseCase(),
    this._transitionStatus = const TransitionQuoteStatusUseCase(),
  });

  final FieldQuoteStore _store;
  final CalculateQuoteTotalsUseCase _calculator;
  final TransitionQuoteStatusUseCase _transitionStatus;

  @override
  Future<List<QuoteEntity>> fetchQuotes({QuoteStatus? status}) async {
    final quotes = _store.quotes
        .map((dto) => dto.toEntity(calculator: _calculator))
        .where((q) => status == null || q.status == status)
        .toList()
      ..sort((a, b) => b.quoteNumber.compareTo(a.quoteNumber));
    return quotes;
  }

  @override
  Future<QuoteEntity> fetchQuoteById(String quoteId) async {
    final dto = _store.quoteById(quoteId);
    if (dto == null) {
      throw QuoteNotFoundError(quoteId);
    }
    return dto.toEntity(calculator: _calculator);
  }

  @override
  Future<QuoteEntity> saveDraft({
    String? existingId,
    required String clientId,
    required String title,
    required String siteAddress,
    required List<QuoteLineItemEntity> items,
    required double discountPercent,
    required double taxPercent,
    required int validUntilDays,
    required String notes,
  }) async {
    final client = _store.clientById(clientId);
    if (client == null) {
      throw const QuoteClientRequiredError();
    }
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const QuoteTitleRequiredError();
    }

    // Validates bounds and rejects empty line-item lists on save.
    _calculator(
      items: items,
      discountPercent: discountPercent,
      taxPercent: taxPercent,
      allowEmptyItems: false,
    );

    final now = _store.now();
    QuoteDto? existing;
    if (existingId != null) {
      existing = _store.quoteById(existingId);
      if (existing == null) {
        throw QuoteNotFoundError(existingId);
      }
      if (existing.status != QuoteStatus.draft) {
        throw QuoteInvalidTransitionError(
          from: existing.status,
          to: QuoteStatus.draft,
        );
      }
    }

    final dto = QuoteDto(
      id: existing?.id ?? _store.allocateId('q'),
      quoteNumber: existing?.quoteNumber ?? _store.allocateQuoteNumber(),
      clientId: client.id,
      clientName: client.name,
      title: trimmedTitle,
      siteAddress: siteAddress.trim().isEmpty
          ? client.propertyAddress
          : siteAddress.trim(),
      status: QuoteStatus.draft,
      items: items.map(QuoteLineItemDto.fromEntity).toList(),
      discountPercent: discountPercent,
      taxPercent: taxPercent,
      validUntilDays: validUntilDays.clamp(1, 365),
      issuedAt: existing?.issuedAt ?? now,
      updatedAt: now,
      notes: notes.trim(),
      scheduledJobId: existing?.scheduledJobId,
    );
    _store.putQuote(dto);
    return dto.toEntity(calculator: _calculator);
  }

  @override
  Future<QuoteEntity> transitionStatus({
    required String quoteId,
    required QuoteStatus target,
  }) async {
    final existing = _store.quoteById(quoteId);
    if (existing == null) {
      throw QuoteNotFoundError(quoteId);
    }
    final validated = _transitionStatus(
      current: existing.status,
      target: target,
    );
    if (validated == QuoteStatus.sent && existing.items.isEmpty) {
      throw const QuoteEmptyItemsError();
    }

    final updated = QuoteDto(
      id: existing.id,
      quoteNumber: existing.quoteNumber,
      clientId: existing.clientId,
      clientName: existing.clientName,
      title: existing.title,
      siteAddress: existing.siteAddress,
      status: validated,
      items: existing.items,
      discountPercent: existing.discountPercent,
      taxPercent: existing.taxPercent,
      validUntilDays: existing.validUntilDays,
      issuedAt: existing.issuedAt,
      updatedAt: _store.now(),
      notes: existing.notes,
      scheduledJobId: existing.scheduledJobId,
    );
    _store.putQuote(updated);
    return updated.toEntity(calculator: _calculator);
  }

  @override
  Future<JobEntity> scheduleJobFromQuote({
    required String quoteId,
    DateTime? preferredStart,
  }) async {
    final existing = _store.quoteById(quoteId);
    if (existing == null) {
      throw QuoteNotFoundError(quoteId);
    }
    if (existing.status != QuoteStatus.approved) {
      throw QuoteInvalidTransitionError(
        from: existing.status,
        to: QuoteStatus.approved,
      );
    }
    if (existing.scheduledJobId != null) {
      throw QuoteAlreadyScheduledError(existing.quoteNumber);
    }

    final now = _store.now();
    final start = preferredStart ??
        DateTime(now.year, now.month, now.day + 1, 9, 0);
    final jobId = _store.allocateId('job');
    final client = _store.clientById(existing.clientId);

    final jobDto = JobDto(
      id: jobId,
      quoteId: existing.id,
      quoteNumber: existing.quoteNumber,
      clientId: existing.clientId,
      clientName: existing.clientName,
      title: existing.title,
      serviceAddress: existing.siteAddress.isNotEmpty
          ? existing.siteAddress
          : (client?.propertyAddress ?? ''),
      scheduledStart: start,
      durationMinutes: 120,
      status: JobStatus.scheduled,
      siteNotes: existing.notes.isNotEmpty
          ? existing.notes
          : (client?.notes ?? 'Review quote line items before starting work.'),
      checklist: <JobChecklistItemDto>[
        JobChecklistItemDto(
          id: _store.allocateId('chk'),
          label: 'Confirm site access and scope for ${existing.quoteNumber}',
          isCompleted: false,
        ),
        JobChecklistItemDto(
          id: _store.allocateId('chk'),
          label: 'Verify parts and equipment staging on arrival',
          isCompleted: false,
        ),
        JobChecklistItemDto(
          id: _store.allocateId('chk'),
          label: 'Test operation and review completion with client',
          isCompleted: false,
        ),
      ],
    );

    _store.putJob(jobDto);
    _store.putQuote(
      QuoteDto(
        id: existing.id,
        quoteNumber: existing.quoteNumber,
        clientId: existing.clientId,
        clientName: existing.clientName,
        title: existing.title,
        siteAddress: existing.siteAddress,
        status: existing.status,
        items: existing.items,
        discountPercent: existing.discountPercent,
        taxPercent: existing.taxPercent,
        validUntilDays: existing.validUntilDays,
        issuedAt: existing.issuedAt,
        updatedAt: now,
        notes: existing.notes,
        scheduledJobId: jobId,
      ),
    );
    return jobDto.toEntity();
  }

  @override
  Future<void> deleteDraft(String quoteId) async {
    final existing = _store.quoteById(quoteId);
    if (existing == null) {
      throw QuoteNotFoundError(quoteId);
    }
    if (existing.status != QuoteStatus.draft) {
      throw QuoteInvalidTransitionError(
        from: existing.status,
        to: QuoteStatus.draft,
      );
    }
    _store.removeQuote(quoteId);
  }

  @override
  Stream<void> watchChanges() => _store.changes.where(
    (event) =>
        event == DataChangeEvent.quotes ||
        event == DataChangeEvent.clients ||
        event == DataChangeEvent.profile,
  );
}
