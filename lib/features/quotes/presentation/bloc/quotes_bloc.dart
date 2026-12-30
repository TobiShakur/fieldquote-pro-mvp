import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../../core/platform/pdf_downloader.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../../../clients/domain/repositories/clients_repository.dart';
import '../../domain/entities/quote_line_item_entity.dart';
import '../../domain/entities/quote_status.dart';
import '../../domain/errors/quotes_error.dart';
import '../../domain/repositories/quotes_repository.dart';
import '../../domain/usecases/format_quote_share_summary_usecase.dart';
import '../../domain/usecases/generate_quote_pdf_usecase.dart';
import 'quotes_actions.dart';
import 'quotes_state.dart';

/// Optional asynchronous loader supplying bundled TTF bytes for PDF Unicode support.
typedef PdfFontLoader = Future<PdfFontBundle?> Function();

/// Pure-Dart BLoC managing quote pipeline, lifecycle transitions, PDF export,
/// duplicate actions, and customer-safe clipboard summaries.
final class QuotesBloc extends Bloc<QuotesAction, QuotesState> {
  QuotesBloc({
    required this._quotesRepository,
    required this._clientsRepository,
    required this._catalogRepository,
    required this._pdfDownloader,
    this._generatePdf = const GenerateQuotePdfUseCase(),
    this._formatSummary = const FormatQuoteShareSummaryUseCase(),
    this._loadFonts,
    bool subscribeToChanges = true,
  }) : super(const QuotesState()) {
    on<LoadQuotesAction>(_onLoadQuotes);
    on<QuotesExternalChangeAction>(_onExternalChange);
    on<SelectQuoteStatusFilterAction>(_onSelectFilter);
    on<UpdateQuoteSearchAction>(_onUpdateSearch);
    on<TransitionQuoteStatusAction>(_onTransitionStatus);
    on<ScheduleJobFromQuoteAction>(_onScheduleJob);
    on<DuplicateQuoteAction>(_onDuplicateQuote);
    on<DeleteDraftQuoteAction>(_onDeleteDraft);
    on<OpenQuotePdfPreviewAction>(_onOpenPdfPreview);
    on<CloseQuotePdfPreviewAction>(_onClosePdfPreview);
    on<DownloadActiveQuotePdfAction>(_onDownloadActivePdf);
    on<CopyQuoteSummaryAction>(_onCopySummary);
    on<ClearQuoteToastAction>(_onClearToast);
    on<ClearQuotesErrorAction>(_onClearError);

    if (subscribeToChanges) {
      _changesSub = _quotesRepository.watchChanges().listen((_) {
        if (!isClosed) {
          add(const QuotesExternalChangeAction());
        }
      });
    }
  }

  final QuotesRepository _quotesRepository;
  final ClientsRepository _clientsRepository;
  final CatalogRepository _catalogRepository;
  final PdfDownloader _pdfDownloader;
  final GenerateQuotePdfUseCase _generatePdf;
  final FormatQuoteShareSummaryUseCase _formatSummary;
  final PdfFontLoader? _loadFonts;
  StreamSubscription<void>? _changesSub;

  Future<PdfFontBundle?> _safeLoadFonts() async {
    final loader = _loadFonts;
    if (loader == null) return null;
    try {
      return await loader();
    } on Object {
      return null;
    }
  }

  Future<void> _onLoadQuotes(
    LoadQuotesAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.quotes.isEmpty) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final quotes = await _quotesRepository.fetchQuotes();
      final profile = await _catalogRepository.fetchProfile();
      emit(
        state.copyWith(
          quotes: quotes,
          targetMarginPercent: profile.targetMarginPercent,
          isLoading: false,
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(isLoading: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isLoading: false,
          error: const QuotesUnexpectedError('load_failed'),
        ),
      );
    }
  }

  Future<void> _onExternalChange(
    QuotesExternalChangeAction event,
    Emitter<QuotesState> emit,
  ) async {
    try {
      final quotes = await _quotesRepository.fetchQuotes();
      final profile = await _catalogRepository.fetchProfile();

      var previewQuote = state.previewQuote;
      var previewClient = state.previewClient;
      var previewProfile = state.previewProfile;
      var previewPdf = state.previewPdf;

      if (previewQuote != null) {
        final refreshed =
            quotes.where((q) => q.id == previewQuote!.id).firstOrNull;
        if (refreshed != null) {
          final client =
              await _clientsRepository.fetchClientById(refreshed.clientId);
          final fonts = await _safeLoadFonts();
          previewQuote = refreshed;
          previewClient = client;
          previewProfile = profile;
          previewPdf = await _generatePdf(
            quote: refreshed,
            client: client,
            profile: profile,
            fonts: fonts,
          );
        }
      }

      emit(
        state.copyWith(
          quotes: quotes,
          targetMarginPercent: profile.targetMarginPercent,
          previewQuote: previewQuote,
          previewClient: previewClient,
          previewProfile: previewProfile,
          previewPdf: previewPdf,
          isLoading: false,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(error: const QuotesUnexpectedError('refresh_failed')),
      );
    }
  }

  void _onSelectFilter(
    SelectQuoteStatusFilterAction event,
    Emitter<QuotesState> emit,
  ) {
    emit(state.copyWith(activeFilter: event.status));
  }

  void _onUpdateSearch(
    UpdateQuoteSearchAction event,
    Emitter<QuotesState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onTransitionStatus(
    TransitionQuoteStatusAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.processingQuoteId != null || state.isGeneratingPdf) return;

    emit(state.copyWith(processingQuoteId: event.quoteId, error: null));
    try {
      final updated = await _quotesRepository.transitionStatus(
        quoteId: event.quoteId,
        target: event.target,
      );
      final quotes = await _quotesRepository.fetchQuotes();
      final message = switch (event.target) {
        QuoteStatus.sent => '${updated.quoteNumber} marked as sent.',
        QuoteStatus.approved => '${updated.quoteNumber} marked as approved.',
        QuoteStatus.declined => '${updated.quoteNumber} marked as declined.',
        QuoteStatus.draft => '${updated.quoteNumber} moved to draft.',
      };

      final updatePreview = state.previewQuote?.id == updated.id;
      var nextPreviewPdf = state.previewPdf;
      if (updatePreview &&
          state.previewClient != null &&
          state.previewProfile != null) {
        final fonts = await _safeLoadFonts();
        nextPreviewPdf = await _generatePdf(
          quote: updated,
          client: state.previewClient!,
          profile: state.previewProfile!,
          fonts: fonts,
        );
      }

      emit(
        state.copyWith(
          quotes: quotes,
          processingQuoteId: null,
          previewQuote: updatePreview ? updated : state.previewQuote,
          previewPdf: updatePreview ? nextPreviewPdf : state.previewPdf,
          feedbackMessage: message,
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(processingQuoteId: null, error: error));
    } on Object {
      emit(
        state.copyWith(
          processingQuoteId: null,
          error: const QuotesUnexpectedError('transition_failed'),
        ),
      );
    }
  }

  Future<void> _onScheduleJob(
    ScheduleJobFromQuoteAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.processingQuoteId != null || state.isGeneratingPdf) return;

    emit(state.copyWith(processingQuoteId: event.quoteId, error: null));
    try {
      final job = await _quotesRepository.scheduleJobFromQuote(
        quoteId: event.quoteId,
        preferredStart: event.preferredStart,
      );
      final quotes = await _quotesRepository.fetchQuotes();
      final updatedQuote = quotes
          .where((q) => q.id == event.quoteId)
          .firstOrNull;
      final updatePreview =
          state.previewQuote?.id == event.quoteId && updatedQuote != null;
      var nextPreviewPdf = state.previewPdf;
      if (updatePreview &&
          state.previewClient != null &&
          state.previewProfile != null) {
        final fonts = await _safeLoadFonts();
        nextPreviewPdf = await _generatePdf(
          quote: updatedQuote,
          client: state.previewClient!,
          profile: state.previewProfile!,
          fonts: fonts,
        );
      }

      emit(
        state.copyWith(
          quotes: quotes,
          processingQuoteId: null,
          previewQuote: updatePreview ? updatedQuote : state.previewQuote,
          previewPdf: updatePreview ? nextPreviewPdf : state.previewPdf,
          feedbackMessage:
              'Job scheduled on timeline for ${job.quoteNumber ?? job.title}.',
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(processingQuoteId: null, error: error));
    } on Object {
      emit(
        state.copyWith(
          processingQuoteId: null,
          error: const QuotesUnexpectedError('schedule_failed'),
        ),
      );
    }
  }

  Future<void> _onDuplicateQuote(
    DuplicateQuoteAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.processingQuoteId != null || state.isGeneratingPdf) return;

    emit(state.copyWith(processingQuoteId: event.quoteId, error: null));
    try {
      final source = await _quotesRepository.fetchQuoteById(event.quoteId);
      final clonedItems = List<QuoteLineItemEntity>.generate(
        source.items.length,
        (index) {
          final item = source.items[index];
          return QuoteLineItemEntity(
            id: 'dup-${source.id}-$index',
            category: item.category,
            sourceSku: item.sourceSku,
            description: item.description,
            quantity: item.quantity,
            unit: item.unit,
            unitPrice: item.unitPrice,
            unitCost: item.unitCost,
          );
        },
        growable: false,
      );
      final duplicated = await _quotesRepository.saveDraft(
        clientId: source.clientId,
        title: '${source.title} (copy)',
        siteAddress: source.siteAddress,
        items: clonedItems,
        discountPercent: source.discountPercent,
        taxPercent: source.taxPercent,
        validUntilDays: source.validUntilDays,
        notes: source.notes,
      );
      final quotes = await _quotesRepository.fetchQuotes();
      emit(
        state.copyWith(
          quotes: quotes,
          processingQuoteId: null,
          feedbackMessage:
              'Duplicated ${source.quoteNumber} as ${duplicated.quoteNumber}.',
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(processingQuoteId: null, error: error));
    } on Object {
      emit(
        state.copyWith(
          processingQuoteId: null,
          error: const QuotesUnexpectedError('duplicate_failed'),
        ),
      );
    }
  }

  Future<void> _onDeleteDraft(
    DeleteDraftQuoteAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.processingQuoteId != null || state.isGeneratingPdf) return;

    emit(state.copyWith(processingQuoteId: event.quoteId, error: null));
    try {
      await _quotesRepository.deleteDraft(event.quoteId);
      final quotes = await _quotesRepository.fetchQuotes();
      final closedDeletedPreview = state.previewQuote?.id == event.quoteId;
      emit(
        state.copyWith(
          quotes: quotes,
          processingQuoteId: null,
          previewQuote: closedDeletedPreview ? null : state.previewQuote,
          previewClient: closedDeletedPreview ? null : state.previewClient,
          previewProfile: closedDeletedPreview ? null : state.previewProfile,
          previewPdf: closedDeletedPreview ? null : state.previewPdf,
          feedbackMessage: 'Draft quote deleted.',
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(processingQuoteId: null, error: error));
    } on Object {
      emit(
        state.copyWith(
          processingQuoteId: null,
          error: const QuotesUnexpectedError('delete_failed'),
        ),
      );
    }
  }

  Future<void> _onOpenPdfPreview(
    OpenQuotePdfPreviewAction event,
    Emitter<QuotesState> emit,
  ) async {
    if (state.processingQuoteId != null || state.isGeneratingPdf) return;

    emit(
      state.copyWith(
        processingQuoteId: event.quoteId,
        isGeneratingPdf: true,
        error: null,
      ),
    );
    try {
      final quote = await _quotesRepository.fetchQuoteById(event.quoteId);
      final client = await _clientsRepository.fetchClientById(quote.clientId);
      final profile = await _catalogRepository.fetchProfile();
      final fonts = await _safeLoadFonts();
      final pdfResult = await _generatePdf(
        quote: quote,
        client: client,
        profile: profile,
        fonts: fonts,
      );
      emit(
        state.copyWith(
          processingQuoteId: null,
          isGeneratingPdf: false,
          previewQuote: quote,
          previewClient: client,
          previewProfile: profile,
          previewPdf: pdfResult,
          error: null,
        ),
      );
    } on QuotesError catch (error) {
      emit(
        state.copyWith(
          processingQuoteId: null,
          isGeneratingPdf: false,
          error: error,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          processingQuoteId: null,
          isGeneratingPdf: false,
          error: const PdfGenerationError('unexpected'),
        ),
      );
    }
  }

  void _onClosePdfPreview(
    CloseQuotePdfPreviewAction event,
    Emitter<QuotesState> emit,
  ) {
    emit(
      state.copyWith(
        previewQuote: null,
        previewClient: null,
        previewProfile: null,
        previewPdf: null,
        isDownloadingPdf: false,
      ),
    );
  }

  Future<void> _onDownloadActivePdf(
    DownloadActiveQuotePdfAction event,
    Emitter<QuotesState> emit,
  ) async {
    final pdf = state.previewPdf;
    if (pdf == null || state.isDownloadingPdf) return;

    emit(state.copyWith(isDownloadingPdf: true, error: null));
    try {
      final result = await _pdfDownloader.download(
        bytes: pdf.bytes,
        fileName: pdf.fileName,
      );
      switch (result) {
        case PdfDownloadSuccess(:final fileName):
          emit(
            state.copyWith(
              isDownloadingPdf: false,
              feedbackMessage: 'Downloaded $fileName.',
            ),
          );
        case PdfDownloadUnsupported():
          emit(
            state.copyWith(
              isDownloadingPdf: false,
              feedbackMessage:
                  'Direct PDF download is available in web browsers. Preview remains ready.',
            ),
          );
        case PdfDownloadFailure(:final message):
          emit(
            state.copyWith(
              isDownloadingPdf: false,
              error: PdfDownloadError(message),
            ),
          );
      }
    } on Object {
      emit(
        state.copyWith(
          isDownloadingPdf: false,
          error: const PdfDownloadError('download_exception'),
        ),
      );
    }
  }

  Future<void> _onCopySummary(
    CopyQuoteSummaryAction event,
    Emitter<QuotesState> emit,
  ) async {
    try {
      final quote = await _quotesRepository.fetchQuoteById(event.quoteId);
      final client = await _clientsRepository.fetchClientById(quote.clientId);
      final profile = await _catalogRepository.fetchProfile();
      final summary = _formatSummary(
        quote: quote,
        client: client,
        profile: profile,
      );
      emit(
        state.copyWith(
          clipboardPayload: summary,
          feedbackMessage: 'Quote summary copied for WhatsApp / Email.',
        ),
      );
    } on QuotesError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(error: const QuotesUnexpectedError('copy_failed')),
      );
    }
  }

  void _onClearToast(
    ClearQuoteToastAction event,
    Emitter<QuotesState> emit,
  ) {
    emit(state.copyWith(feedbackMessage: null, clipboardPayload: null));
  }

  void _onClearError(
    ClearQuotesErrorAction event,
    Emitter<QuotesState> emit,
  ) {
    emit(state.copyWith(error: null));
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
