import 'package:fieldquote_pro_mvp/core/data/fieldquote_seed_data.dart';
import 'package:fieldquote_pro_mvp/core/utils/currency_formatter.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_totals_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/format_quote_share_summary_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = FormatQuoteShareSummaryUseCase();
  DateTime fixedClock() => DateTime(2028, 7, 1, 9, 0);

  test('formats customer summary cleanly and omits internal cost and margin', () {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final quote = seed.quotes['q-2044']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity();
    final profile = seed.profile.toEntity();

    final text = formatter(quote: quote, client: client, profile: profile);

    expect(text, contains(profile.licenseNumber));
    expect(text, contains(quote.quoteNumber));
    expect(text, contains('Discount (5%)'));
    expect(text, contains(CurrencyFormatter.formatUsd(quote.totals.grandTotal)));
    expect(text, contains(profile.paymentTerms));
    expect(text, isNot(contains(CurrencyFormatter.formatUsd(quote.totals.internalCostTotal))));
    expect(text, isNot(contains(CurrencyFormatter.formatUsd(quote.totals.grossProfit))));
    expect(text.toLowerCase(), isNot(contains('margin')));
    expect(text.toLowerCase(), isNot(contains('cost')));
  });

  test('throws QuoteEmptyItemsError when quote has zero items', () {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final client = seed.clients['cli-001']!.toEntity();
    final profile = seed.profile.toEntity();
    final empty = QuoteEntity(
      id: 'q-empty',
      quoteNumber: 'FQ-9000',
      clientId: client.id,
      clientName: client.name,
      title: 'Empty',
      siteAddress: '',
      status: QuoteStatus.draft,
      items: const [],
      discountPercent: 0,
      taxPercent: 8.25,
      validUntilDays: 14,
      issuedAt: fixedClock(),
      updatedAt: fixedClock(),
      notes: '',
      totals: QuoteTotalsEntity.zero,
    );

    expect(
      () => formatter(quote: empty, client: client, profile: profile),
      throwsA(isA<QuoteEmptyItemsError>()),
    );
  });

  test('strips C1 controls, zero-width chars, and bidi overrides from share summary', () {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final quote = seed.quotes['q-2044']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity().copyWith(
      name: 'Elena\u202E\u200B\x85 Morales',
    );
    final profile = seed.profile.toEntity().copyWith(
      paymentTerms: 'Net\uFEFF 15\u2066 only.',
    );

    final text = formatter(quote: quote, client: client, profile: profile);
    expect(text, contains('Prepared for: Elena Morales'));
    expect(text, contains('Terms: Net 15 only.'));
    expect(text, isNot(contains('\u202E')));
    expect(text, isNot(contains('\u200B')));
    expect(text, isNot(contains('\uFEFF')));
    expect(text, isNot(contains('\u2066')));
  });
}
