import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../catalog/domain/entities/catalog_item_entity.dart';
import '../../../clients/domain/entities/client_summary_entity.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_line_item_entity.dart';
import '../../domain/entities/quote_totals_entity.dart';
import '../../domain/errors/quotes_error.dart';

const Object _unset = Object();

/// Immutable state emitted by [QuoteBuilderBloc] while editing a draft quote.
@immutable
final class QuoteBuilderState extends Equatable {
  const QuoteBuilderState({
    this.isInitialized = false,
    this.editingQuoteId,
    this.editingQuoteNumber,
    this.selectedClientId,
    this.availableClients = const <ClientSummaryEntity>[],
    this.availableCatalogItems = const <CatalogItemEntity>[],
    this.title = '',
    this.siteAddress = '',
    this.notes = '',
    this.validUntilDays = 14,
    this.discountPercent = 0,
    this.taxPercent = 8.25,
    this.targetMarginPercent = 35.0,
    this.items = const <QuoteLineItemEntity>[],
    this.totals = QuoteTotalsEntity.zero,
    this.isSaving = false,
    this.isSavedSuccess = false,
    this.openPreviewAfterSave = false,
    this.savedQuote,
    this.error,
    this.showErrorDialog = false,
    this.errorSequence = 0,
  });

  final bool isInitialized;
  final String? editingQuoteId;
  final String? editingQuoteNumber;
  final String? selectedClientId;
  final List<ClientSummaryEntity> availableClients;
  final List<CatalogItemEntity> availableCatalogItems;
  final String title;
  final String siteAddress;
  final String notes;
  final int validUntilDays;
  final double discountPercent;
  final double taxPercent;
  final double targetMarginPercent;
  final List<QuoteLineItemEntity> items;
  final QuoteTotalsEntity totals;
  final bool isSaving;
  final bool isSavedSuccess;
  final bool openPreviewAfterSave;
  final QuoteEntity? savedQuote;
  final QuotesError? error;
  final bool showErrorDialog;
  final int errorSequence;

  QuoteBuilderState copyWith({
    bool? isInitialized,
    Object? editingQuoteId = _unset,
    Object? editingQuoteNumber = _unset,
    Object? selectedClientId = _unset,
    List<ClientSummaryEntity>? availableClients,
    List<CatalogItemEntity>? availableCatalogItems,
    String? title,
    String? siteAddress,
    String? notes,
    int? validUntilDays,
    double? discountPercent,
    double? taxPercent,
    double? targetMarginPercent,
    List<QuoteLineItemEntity>? items,
    QuoteTotalsEntity? totals,
    bool? isSaving,
    bool? isSavedSuccess,
    bool? openPreviewAfterSave,
    Object? savedQuote = _unset,
    Object? error = _unset,
    bool? showErrorDialog,
    int? errorSequence,
  }) {
    return QuoteBuilderState(
      isInitialized: isInitialized ?? this.isInitialized,
      editingQuoteId: identical(editingQuoteId, _unset)
          ? this.editingQuoteId
          : editingQuoteId as String?,
      editingQuoteNumber: identical(editingQuoteNumber, _unset)
          ? this.editingQuoteNumber
          : editingQuoteNumber as String?,
      selectedClientId: identical(selectedClientId, _unset)
          ? this.selectedClientId
          : selectedClientId as String?,
      availableClients: availableClients ?? this.availableClients,
      availableCatalogItems:
          availableCatalogItems ?? this.availableCatalogItems,
      title: title ?? this.title,
      siteAddress: siteAddress ?? this.siteAddress,
      notes: notes ?? this.notes,
      validUntilDays: validUntilDays ?? this.validUntilDays,
      discountPercent: discountPercent ?? this.discountPercent,
      taxPercent: taxPercent ?? this.taxPercent,
      targetMarginPercent: targetMarginPercent ?? this.targetMarginPercent,
      items: items ?? this.items,
      totals: totals ?? this.totals,
      isSaving: isSaving ?? this.isSaving,
      isSavedSuccess: isSavedSuccess ?? this.isSavedSuccess,
      openPreviewAfterSave: openPreviewAfterSave ?? this.openPreviewAfterSave,
      savedQuote: identical(savedQuote, _unset)
          ? this.savedQuote
          : savedQuote as QuoteEntity?,
      error: identical(error, _unset) ? this.error : error as QuotesError?,
      showErrorDialog: showErrorDialog ?? this.showErrorDialog,
      errorSequence: errorSequence ?? this.errorSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    isInitialized,
    editingQuoteId,
    editingQuoteNumber,
    selectedClientId,
    availableClients,
    availableCatalogItems,
    title,
    siteAddress,
    notes,
    validUntilDays,
    discountPercent,
    taxPercent,
    targetMarginPercent,
    items,
    totals,
    isSaving,
    isSavedSuccess,
    openPreviewAfterSave,
    savedQuote,
    error,
    showErrorDialog,
    errorSequence,
  ];
}
