import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../catalog/domain/entities/business_profile_entity.dart';
import '../../../clients/domain/entities/client_entity.dart';
import '../../domain/entities/pdf_document_result.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_status.dart';
import '../../domain/errors/quotes_error.dart';

const Object _unset = Object();

/// Immutable state emitted by [QuotesBloc].
@immutable
final class QuotesState extends Equatable {
  const QuotesState({
    this.quotes = const <QuoteEntity>[],
    this.activeFilter,
    this.searchQuery = '',
    this.targetMarginPercent = 35.0,
    this.isLoading = false,
    this.processingQuoteId,
    this.isGeneratingPdf = false,
    this.isDownloadingPdf = false,
    this.previewQuote,
    this.previewClient,
    this.previewProfile,
    this.previewPdf,
    this.clipboardPayload,
    this.feedbackMessage,
    this.error,
  });

  final List<QuoteEntity> quotes;
  final QuoteStatus? activeFilter;
  final String searchQuery;
  final double targetMarginPercent;
  final bool isLoading;
  final String? processingQuoteId;
  final bool isGeneratingPdf;
  final bool isDownloadingPdf;
  final QuoteEntity? previewQuote;
  final ClientEntity? previewClient;
  final BusinessProfileEntity? previewProfile;
  final PdfDocumentResult? previewPdf;
  final String? clipboardPayload;
  final String? feedbackMessage;
  final QuotesError? error;

  List<QuoteEntity> get filteredQuotes {
    final normalized = searchQuery.trim().toLowerCase();
    return quotes
        .where((quote) {
          final matchesStatus =
              activeFilter == null || quote.status == activeFilter;
          final matchesSearch = normalized.isEmpty ||
              quote.quoteNumber.toLowerCase().contains(normalized) ||
              quote.clientName.toLowerCase().contains(normalized) ||
              quote.title.toLowerCase().contains(normalized);
          return matchesStatus && matchesSearch;
        })
        .toList(growable: false);
  }

  Map<QuoteStatus?, int> get statusCounts => <QuoteStatus?, int>{
    null: quotes.length,
    QuoteStatus.draft:
        quotes.where((q) => q.status == QuoteStatus.draft).length,
    QuoteStatus.sent: quotes.where((q) => q.status == QuoteStatus.sent).length,
    QuoteStatus.approved:
        quotes.where((q) => q.status == QuoteStatus.approved).length,
    QuoteStatus.declined:
        quotes.where((q) => q.status == QuoteStatus.declined).length,
  };

  QuotesState copyWith({
    List<QuoteEntity>? quotes,
    Object? activeFilter = _unset,
    String? searchQuery,
    double? targetMarginPercent,
    bool? isLoading,
    Object? processingQuoteId = _unset,
    bool? isGeneratingPdf,
    bool? isDownloadingPdf,
    Object? previewQuote = _unset,
    Object? previewClient = _unset,
    Object? previewProfile = _unset,
    Object? previewPdf = _unset,
    Object? clipboardPayload = _unset,
    Object? feedbackMessage = _unset,
    Object? error = _unset,
  }) {
    return QuotesState(
      quotes: quotes ?? this.quotes,
      activeFilter: identical(activeFilter, _unset)
          ? this.activeFilter
          : activeFilter as QuoteStatus?,
      searchQuery: searchQuery ?? this.searchQuery,
      targetMarginPercent: targetMarginPercent ?? this.targetMarginPercent,
      isLoading: isLoading ?? this.isLoading,
      processingQuoteId: identical(processingQuoteId, _unset)
          ? this.processingQuoteId
          : processingQuoteId as String?,
      isGeneratingPdf: isGeneratingPdf ?? this.isGeneratingPdf,
      isDownloadingPdf: isDownloadingPdf ?? this.isDownloadingPdf,
      previewQuote: identical(previewQuote, _unset)
          ? this.previewQuote
          : previewQuote as QuoteEntity?,
      previewClient: identical(previewClient, _unset)
          ? this.previewClient
          : previewClient as ClientEntity?,
      previewProfile: identical(previewProfile, _unset)
          ? this.previewProfile
          : previewProfile as BusinessProfileEntity?,
      previewPdf: identical(previewPdf, _unset)
          ? this.previewPdf
          : previewPdf as PdfDocumentResult?,
      clipboardPayload: identical(clipboardPayload, _unset)
          ? this.clipboardPayload
          : clipboardPayload as String?,
      feedbackMessage: identical(feedbackMessage, _unset)
          ? this.feedbackMessage
          : feedbackMessage as String?,
      error: identical(error, _unset) ? this.error : error as QuotesError?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    quotes,
    activeFilter,
    searchQuery,
    targetMarginPercent,
    isLoading,
    processingQuoteId,
    isGeneratingPdf,
    isDownloadingPdf,
    previewQuote,
    previewClient,
    previewProfile,
    previewPdf,
    clipboardPayload,
    feedbackMessage,
    error,
  ];
}
