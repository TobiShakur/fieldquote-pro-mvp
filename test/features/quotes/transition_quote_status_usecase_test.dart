import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/transition_quote_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const transition = TransitionQuoteStatusUseCase();

  test('allows legal transitions draft->sent, sent->approved, sent->declined', () {
    expect(transition(current: QuoteStatus.draft, target: QuoteStatus.sent), QuoteStatus.sent);
    expect(transition(current: QuoteStatus.sent, target: QuoteStatus.approved), QuoteStatus.approved);
    expect(transition(current: QuoteStatus.sent, target: QuoteStatus.declined), QuoteStatus.declined);
  });

  test('rejects draft->approved', () {
    expect(
      () => transition(current: QuoteStatus.draft, target: QuoteStatus.approved),
      throwsA(isA<QuoteInvalidTransitionError>()),
    );
  });

  test('rejects approved->draft', () {
    expect(
      () => transition(current: QuoteStatus.approved, target: QuoteStatus.draft),
      throwsA(isA<QuoteInvalidTransitionError>()),
    );
  });

  test('rejects declined->approved', () {
    expect(
      () => transition(current: QuoteStatus.declined, target: QuoteStatus.approved),
      throwsA(isA<QuoteInvalidTransitionError>()),
    );
  });

  test('rejects sent->draft', () {
    expect(
      () => transition(current: QuoteStatus.sent, target: QuoteStatus.draft),
      throwsA(isA<QuoteInvalidTransitionError>()),
    );
  });
}
