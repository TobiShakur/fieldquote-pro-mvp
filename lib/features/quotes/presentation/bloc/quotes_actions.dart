import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../domain/entities/quote_status.dart';

/// Actions accepted by [QuotesBloc].
@immutable
sealed class QuotesAction extends Equatable {
  const QuotesAction();

  @override
  List<Object?> get props => const <Object?>[];
}

final class LoadQuotesAction extends QuotesAction {
  const LoadQuotesAction();
}

final class SelectQuoteStatusFilterAction extends QuotesAction {
  const SelectQuoteStatusFilterAction(this.status);
  final QuoteStatus? status;

  @override
  List<Object?> get props => <Object?>[status];
}

final class UpdateQuoteSearchAction extends QuotesAction {
  const UpdateQuoteSearchAction(this.query);
  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

final class TransitionQuoteStatusAction extends QuotesAction {
  const TransitionQuoteStatusAction({
    required this.quoteId,
    required this.target,
  });

  final String quoteId;
  final QuoteStatus target;

  @override
  List<Object?> get props => <Object?>[quoteId, target];
}

final class ScheduleJobFromQuoteAction extends QuotesAction {
  const ScheduleJobFromQuoteAction({
    required this.quoteId,
    this.preferredStart,
  });

  final String quoteId;
  final DateTime? preferredStart;

  @override
  List<Object?> get props => <Object?>[quoteId, preferredStart];
}

final class DeleteDraftQuoteAction extends QuotesAction {
  const DeleteDraftQuoteAction(this.quoteId);
  final String quoteId;

  @override
  List<Object?> get props => <Object?>[quoteId];
}

final class OpenQuotePdfPreviewAction extends QuotesAction {
  const OpenQuotePdfPreviewAction(this.quoteId);
  final String quoteId;

  @override
  List<Object?> get props => <Object?>[quoteId];
}

final class CloseQuotePdfPreviewAction extends QuotesAction {
  const CloseQuotePdfPreviewAction();
}

final class DownloadActiveQuotePdfAction extends QuotesAction {
  const DownloadActiveQuotePdfAction();
}

final class CopyQuoteSummaryAction extends QuotesAction {
  const CopyQuoteSummaryAction(this.quoteId);
  final String quoteId;

  @override
  List<Object?> get props => <Object?>[quoteId];
}

final class ClearQuoteToastAction extends QuotesAction {
  const ClearQuoteToastAction();
}

final class ClearQuotesErrorAction extends QuotesAction {
  const ClearQuotesErrorAction();
}

final class QuotesExternalChangeAction extends QuotesAction {
  const QuotesExternalChangeAction();
}

final class DuplicateQuoteAction extends QuotesAction {
  const DuplicateQuoteAction(this.quoteId);
  final String quoteId;

  @override
  List<Object?> get props => <Object?>[quoteId];
}
