import '../../../../core/data/data_change_event.dart';
import '../../../../core/data/fieldquote_store.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../../../quotes/domain/entities/quote_entity.dart';
import '../../../quotes/domain/entities/quote_status.dart';
import '../../../schedule/domain/entities/job_entity.dart';
import '../../domain/entities/client_entity.dart';
import '../../domain/entities/client_summary_entity.dart';
import '../../domain/errors/clients_error.dart';
import '../../domain/repositories/clients_repository.dart';
import '../../domain/usecases/validate_client_usecase.dart';
import '../models/client_dto.dart';

/// In-memory reactive [ClientsRepository] computing lifetime billed dynamically.
final class LocalClientsRepository implements ClientsRepository {
  LocalClientsRepository({
    required this._store,
    this._validator = const ValidateClientUseCase(),
  });

  final FieldQuoteStore _store;
  final ValidateClientUseCase _validator;

  @override
  Future<List<ClientSummaryEntity>> fetchClientSummaries() async {
    final quotes = _store.quotes.map((dto) => dto.toEntity()).toList();
    final jobs = _store.jobs.map((dto) => dto.toEntity()).toList();

    final summaries = _store.clients.map((dto) {
      final client = dto.toEntity();
      final clientQuotes = quotes.where((q) => q.clientId == client.id).toList();
      final clientJobs = jobs.where((j) => j.clientId == client.id).toList();
      var billedCents = 0;
      for (final quote in clientQuotes) {
        final total = quote.totals.grandTotal;
        if (quote.status == QuoteStatus.approved && total.isFinite && total >= 0) {
          final cents = CurrencyFormatter.toCents(total);
          billedCents = (billedCents + cents)
              .clamp(0, DomainBounds.maxAccumulatedCents);
        }
      }
      return ClientSummaryEntity(
        client: client,
        lifetimeBilled: CurrencyFormatter.fromCents(billedCents),
        linkedQuotesCount: clientQuotes.length,
        linkedJobsCount: clientJobs.length,
      );
    }).toList()
      ..sort((a, b) => a.client.name.compareTo(b.client.name));

    return summaries;
  }

  @override
  Future<ClientEntity> fetchClientById(String clientId) async {
    final dto = _store.clientById(clientId);
    if (dto == null) {
      throw ClientNotFoundError(clientId);
    }
    return dto.toEntity();
  }

  @override
  Future<ClientEntity> saveClient(ClientEntity client) async {
    final existingClients =
        _store.clients.map((dto) => dto.toEntity()).toList();
    final isEditing = client.id.isNotEmpty && _store.clientById(client.id) != null;

    _validator(
      candidate: client,
      existingClients: existingClients,
      editingClientId: isEditing ? client.id : null,
    );

    final normalized = client.copyWith(
      id: isEditing ? client.id : _store.allocateId('cli'),
      name: client.name.trim(),
      contactName: client.contactName.trim(),
      email: client.email.trim(),
      phone: client.phone.trim(),
      propertyAddress: client.propertyAddress.trim(),
      notes: client.notes.trim(),
      createdAt: isEditing ? client.createdAt : _store.now(),
    );
    _store.putClient(ClientDto.fromEntity(normalized));
    return normalized;
  }

  @override
  Future<({List<QuoteEntity> quotes, List<JobEntity> jobs})> fetchClientHistory(
    String clientId,
  ) async {
    if (_store.clientById(clientId) == null) {
      throw ClientNotFoundError(clientId);
    }
    final quotes = _store.quotes
        .map((dto) => dto.toEntity())
        .where((q) => q.clientId == clientId)
        .toList()
      ..sort((a, b) => b.quoteNumber.compareTo(a.quoteNumber));
    final jobs = _store.jobs
        .map((dto) => dto.toEntity())
        .where((j) => j.clientId == clientId)
        .toList()
      ..sort((a, b) => b.scheduledStart.compareTo(a.scheduledStart));
    return (quotes: quotes, jobs: jobs);
  }

  @override
  Stream<void> watchChanges() => _store.changes.where(
    (event) =>
        event == DataChangeEvent.clients ||
        event == DataChangeEvent.quotes ||
        event == DataChangeEvent.jobs,
  );
}
