import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../../core/utils/domain_bounds.dart';
import '../../../catalog/domain/entities/catalog_item_entity.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../../../clients/domain/repositories/clients_repository.dart';
import '../../domain/entities/quote_line_item_category.dart';
import '../../domain/entities/quote_line_item_entity.dart';
import '../../domain/entities/quote_totals_entity.dart';
import '../../domain/errors/quotes_error.dart';
import '../../domain/repositories/quotes_repository.dart';
import '../../domain/usecases/calculate_quote_totals_usecase.dart';
import 'quote_builder_actions.dart';
import 'quote_builder_state.dart';

/// Pure-Dart BLoC isolating live Quote Builder edits and margin calculations
/// from the quotes pipeline list.
final class QuoteBuilderBloc
    extends Bloc<QuoteBuilderAction, QuoteBuilderState> {
  QuoteBuilderBloc({
    required this._quotesRepository,
    required this._clientsRepository,
    required this._catalogRepository,
    this._calculator = const CalculateQuoteTotalsUseCase(),
    bool subscribeToChanges = true,
  }) : super(const QuoteBuilderState()) {
    on<InitQuoteBuilderAction>(_onInit);
    on<RefreshBuilderSourcesAction>(_onRefreshSources);
    on<SelectBuilderClientAction>(_onSelectClient);
    on<UpdateBuilderMetaAction>(_onUpdateMeta);
    on<AddBlankLineItemAction>(_onAddBlankRow);
    on<InsertCatalogItemAction>(_onInsertCatalogItem);
    on<UpdateLineItemAction>(_onUpdateLineItem);
    on<RemoveLineItemAction>(_onRemoveLineItem);
    on<SubmitQuoteDraftAction>(_onSubmit);
    on<EmitBuilderErrorAction>(_onEmitError);
    on<ClearBuilderErrorAction>(_onClearError);

    if (subscribeToChanges) {
      _clientsSub = _clientsRepository.watchChanges().listen((_) {
        if (!isClosed) add(const RefreshBuilderSourcesAction());
      });
      _catalogSub = _catalogRepository.watchChanges().listen((_) {
        if (!isClosed) add(const RefreshBuilderSourcesAction());
      });
    }
  }

  final QuotesRepository _quotesRepository;
  final ClientsRepository _clientsRepository;
  final CatalogRepository _catalogRepository;
  final CalculateQuoteTotalsUseCase _calculator;
  StreamSubscription<void>? _clientsSub;
  StreamSubscription<void>? _catalogSub;
  int _rowCounter = 0;

  String _nextRowId() {
    _rowCounter++;
    return 'row-$_rowCounter';
  }

  QuoteLineItemEntity _snapshotFromCatalog(CatalogItemEntity item) {
    return QuoteLineItemEntity(
      id: _nextRowId(),
      category: item.category,
      sourceSku: item.sku,
      description: item.name,
      quantity: 1,
      unit: item.unit,
      unitPrice: item.unitPrice,
      unitCost: item.unitCost,
    );
  }

  ({QuoteTotalsEntity totals, QuotesError? error}) _computeWithError({
    required List<QuoteLineItemEntity> items,
    required double discountPercent,
    required double taxPercent,
  }) {
    try {
      return (
        totals: _calculator(
          items: items,
          discountPercent: discountPercent,
          taxPercent: taxPercent,
          allowEmptyItems: true,
        ),
        error: null,
      );
    } on QuotesError catch (error) {
      return (totals: state.totals, error: error);
    }
  }

  Future<void> _onInit(
    InitQuoteBuilderAction event,
    Emitter<QuoteBuilderState> emit,
  ) async {
    try {
      final clients = await _clientsRepository.fetchClientSummaries();
      final catalogItems = await _catalogRepository.fetchItems();
      final profile = await _catalogRepository.fetchProfile();

      final draft = event.editingDraft;
      if (draft != null) {
        final computed = _computeWithError(
          items: draft.items,
          discountPercent: draft.discountPercent,
          taxPercent: draft.taxPercent,
        );
        emit(
          QuoteBuilderState(
            isInitialized: true,
            editingQuoteId: draft.id,
            editingQuoteNumber: draft.quoteNumber,
            selectedClientId: draft.clientId,
            availableClients: clients,
            availableCatalogItems: catalogItems,
            title: draft.title,
            siteAddress: draft.siteAddress,
            notes: draft.notes,
            validUntilDays: draft.validUntilDays,
            discountPercent: draft.discountPercent,
            taxPercent: draft.taxPercent,
            targetMarginPercent: profile.targetMarginPercent,
            items: draft.items,
            totals: computed.totals,
            error: computed.error,
          ),
        );
        return;
      }

      final initialItems = event.initialCatalogItem != null
          ? <QuoteLineItemEntity>[_snapshotFromCatalog(event.initialCatalogItem!)]
          : const <QuoteLineItemEntity>[];

      final preselectedClient = event.preselectedClientId != null
          ? clients
              .where((c) => c.client.id == event.preselectedClientId)
              .firstOrNull
          : null;

      final computed = _computeWithError(
        items: initialItems,
        discountPercent: 0,
        taxPercent: profile.defaultTaxPercent,
      );
      emit(
        QuoteBuilderState(
          isInitialized: true,
          selectedClientId: event.preselectedClientId,
          availableClients: clients,
          availableCatalogItems: catalogItems,
          siteAddress: preselectedClient?.client.propertyAddress ?? '',
          validUntilDays: profile.defaultValidUntilDays,
          taxPercent: profile.defaultTaxPercent,
          targetMarginPercent: profile.targetMarginPercent,
          items: initialItems,
          totals: computed.totals,
          error: computed.error,
        ),
      );
    } on QuotesError catch (error) {
      emit(
        state.copyWith(
          isInitialized: true,
          error: error,
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          isInitialized: true,
          error: const QuotesUnexpectedError('init_failed'),
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
    }
  }

  Future<void> _onRefreshSources(
    RefreshBuilderSourcesAction event,
    Emitter<QuoteBuilderState> emit,
  ) async {
    try {
      final previousIds =
          state.availableClients.map((c) => c.client.id).toSet();
      final clients = await _clientsRepository.fetchClientSummaries();
      final catalogItems = await _catalogRepository.fetchItems();
      final profile = await _catalogRepository.fetchProfile();

      String? selectedId = state.selectedClientId;
      var siteAddress = state.siteAddress;
      if (selectedId == null && clients.length > previousIds.length) {
        final newlyAdded = clients
            .where((c) => !previousIds.contains(c.client.id))
            .firstOrNull;
        if (newlyAdded != null) {
          selectedId = newlyAdded.client.id;
          if (siteAddress.trim().isEmpty) {
            siteAddress = newlyAdded.client.propertyAddress;
          }
        }
      }

      emit(
        state.copyWith(
          availableClients: clients,
          availableCatalogItems: catalogItems,
          selectedClientId: selectedId,
          siteAddress: siteAddress,
          targetMarginPercent: profile.targetMarginPercent,
        ),
      );
    } on QuotesError catch (error) {
      emit(
        state.copyWith(
          error: error,
          showErrorDialog: false,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          error: const QuotesUnexpectedError('refresh_sources_failed'),
          showErrorDialog: false,
        ),
      );
    }
  }

  void _onSelectClient(
    SelectBuilderClientAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    final match = state.availableClients
        .where((c) => c.client.id == event.clientId)
        .firstOrNull;
    emit(
      state.copyWith(
        selectedClientId: event.clientId,
        siteAddress: state.siteAddress.trim().isEmpty
            ? (match?.client.propertyAddress ?? '')
            : state.siteAddress,
      ),
    );
  }

  void _onUpdateMeta(
    UpdateBuilderMetaAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    final nextDiscount = event.discountPercent ?? state.discountPercent;
    final nextTax = event.taxPercent ?? state.taxPercent;
    final nextValidDays = event.validUntilDays ?? state.validUntilDays;
    final computed = _computeWithError(
      items: state.items,
      discountPercent: nextDiscount,
      taxPercent: nextTax,
    );

    emit(
      state.copyWith(
        title: event.title ?? state.title,
        siteAddress: event.siteAddress ?? state.siteAddress,
        notes: event.notes ?? state.notes,
        validUntilDays: nextValidDays,
        discountPercent: nextDiscount,
        taxPercent: nextTax,
        totals: computed.totals,
        error: computed.error,
        showErrorDialog: false,
      ),
    );
  }

  void _onAddBlankRow(
    AddBlankLineItemAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    if (state.items.length >= DomainBounds.maxLineItems) {
      emit(
        state.copyWith(
          error: const QuoteLineItemLimitError(),
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
      return;
    }

    final defaultUnit = switch (event.category) {
      QuoteLineItemCategory.labor => 'hr',
      QuoteLineItemCategory.material => 'lot',
      QuoteLineItemCategory.equipment => 'ea',
    };
    final row = QuoteLineItemEntity(
      id: _nextRowId(),
      category: event.category,
      description: '',
      quantity: 1,
      unit: defaultUnit,
      unitPrice: 0,
      unitCost: 0,
    );
    final nextItems = <QuoteLineItemEntity>[...state.items, row];
    final computed = _computeWithError(
      items: nextItems,
      discountPercent: state.discountPercent,
      taxPercent: state.taxPercent,
    );
    emit(
      state.copyWith(
        items: nextItems,
        totals: computed.totals,
        error: computed.error,
        showErrorDialog: false,
      ),
    );
  }

  void _onInsertCatalogItem(
    InsertCatalogItemAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    if (state.items.length >= DomainBounds.maxLineItems) {
      emit(
        state.copyWith(
          error: const QuoteLineItemLimitError(),
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
      return;
    }

    final snapshot = _snapshotFromCatalog(event.item);
    final nextItems = <QuoteLineItemEntity>[...state.items, snapshot];
    final computed = _computeWithError(
      items: nextItems,
      discountPercent: state.discountPercent,
      taxPercent: state.taxPercent,
    );
    emit(
      state.copyWith(
        items: nextItems,
        totals: computed.totals,
        error: computed.error,
        showErrorDialog: false,
      ),
    );
  }

  void _onUpdateLineItem(
    UpdateLineItemAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    final nextItems = state.items
        .map((item) => item.id == event.updated.id ? event.updated : item)
        .toList(growable: false);
    final computed = _computeWithError(
      items: nextItems,
      discountPercent: state.discountPercent,
      taxPercent: state.taxPercent,
    );
    emit(
      state.copyWith(
        items: nextItems,
        totals: computed.totals,
        error: computed.error,
        showErrorDialog: false,
      ),
    );
  }

  void _onRemoveLineItem(
    RemoveLineItemAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    final nextItems = state.items
        .where((item) => item.id != event.itemId)
        .toList(growable: false);
    final computed = _computeWithError(
      items: nextItems,
      discountPercent: state.discountPercent,
      taxPercent: state.taxPercent,
    );
    emit(
      state.copyWith(
        items: nextItems,
        totals: computed.totals,
        error: computed.error,
        showErrorDialog: false,
      ),
    );
  }

  Future<void> _onSubmit(
    SubmitQuoteDraftAction event,
    Emitter<QuoteBuilderState> emit,
  ) async {
    if (state.isSaving) return;

    void reject(QuotesError error) {
      emit(
        state.copyWith(
          error: error,
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
    }

    if (state.selectedClientId == null || state.selectedClientId!.isEmpty) {
      reject(const QuoteClientRequiredError());
      return;
    }
    if (state.title.trim().isEmpty) {
      reject(const QuoteTitleRequiredError());
      return;
    }
    if (state.items.isEmpty) {
      reject(const QuoteEmptyItemsError());
      return;
    }
    if (!DomainBounds.isFiniteInRange(state.discountPercent, min: 0, max: 100)) {
      reject(const QuoteInvalidDiscountError());
      return;
    }
    if (!DomainBounds.isFiniteInRange(state.taxPercent, min: 0, max: 50)) {
      reject(const QuoteInvalidTaxError());
      return;
    }
    if (state.validUntilDays < 1 || state.validUntilDays > 365) {
      reject(const QuotesUnexpectedError('invalid_valid_days'));
      return;
    }

    emit(
      state.copyWith(
        isSaving: true,
        error: null,
        showErrorDialog: false,
      ),
    );
    try {
      final saved = await _quotesRepository.saveDraft(
        existingId: state.editingQuoteId,
        clientId: state.selectedClientId!,
        title: state.title,
        siteAddress: state.siteAddress,
        items: state.items,
        discountPercent: state.discountPercent,
        taxPercent: state.taxPercent,
        validUntilDays: state.validUntilDays,
        notes: state.notes,
      );
      emit(
        state.copyWith(
          isSaving: false,
          isSavedSuccess: true,
          openPreviewAfterSave: event.openPreview,
          savedQuote: saved,
          error: null,
          showErrorDialog: false,
        ),
      );
    } on QuotesError catch (error) {
      emit(
        state.copyWith(
          isSaving: false,
          error: error,
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          isSaving: false,
          error: const QuotesUnexpectedError('save_failed'),
          showErrorDialog: true,
          errorSequence: state.errorSequence + 1,
        ),
      );
    }
  }

  void _onEmitError(
    EmitBuilderErrorAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    emit(
      state.copyWith(
        error: event.error,
        showErrorDialog: false,
      ),
    );
  }

  void _onClearError(
    ClearBuilderErrorAction event,
    Emitter<QuoteBuilderState> emit,
  ) {
    emit(state.copyWith(error: null, showErrorDialog: false));
  }

  @override
  Future<void> close() async {
    await _clientsSub?.cancel();
    await _catalogSub?.cancel();
    return super.close();
  }
}
