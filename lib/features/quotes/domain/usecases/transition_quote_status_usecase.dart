import '../entities/quote_status.dart';
import '../errors/quotes_error.dart';

/// Strict quote state machine: Draft -> Sent -> Approved | Declined.
final class TransitionQuoteStatusUseCase {
  const TransitionQuoteStatusUseCase();

  QuoteStatus call({
    required QuoteStatus current,
    required QuoteStatus target,
  }) {
    final isAllowed = switch ((current, target)) {
      (QuoteStatus.draft, QuoteStatus.sent) => true,
      (QuoteStatus.sent, QuoteStatus.approved) => true,
      (QuoteStatus.sent, QuoteStatus.declined) => true,
      _ => false,
    };
    if (!isAllowed) {
      throw QuoteInvalidTransitionError(from: current, to: target);
    }
    return target;
  }
}
