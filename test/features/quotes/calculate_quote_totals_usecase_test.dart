import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/calculate_quote_totals_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = CalculateQuoteTotalsUseCase();

  QuoteLineItemEntity item({
    double qty = 1,
    double price = 100,
    double cost = 60,
  }) => QuoteLineItemEntity(
    id: 'i1',
    category: QuoteLineItemCategory.labor,
    description: 'Service',
    quantity: qty,
    unit: 'hr',
    unitPrice: price,
    unitCost: cost,
  );

  test('computes exact integer-cent math without floating point drift', () {
    final totals = calculator(
      items: [item(price: 0.10, cost: 0.05), item(price: 0.20, cost: 0.10)],
      discountPercent: 0,
      taxPercent: 0,
    );
    expect(totals.subtotal, 0.30);
    expect(totals.grandTotal, 0.30);
    expect(totals.internalCostTotal, 0.15);
    expect(totals.grossProfit, 0.15);
    expect(totals.grossMarginPercent, 50.0);
  });

  test('applies discount before tax and computes pre-tax gross margin', () {
    final totals = calculator(
      items: [item(qty: 2, price: 500, cost: 300)],
      discountPercent: 10,
      taxPercent: 8.25,
    );
    expect(totals.subtotal, 1000.00);
    expect(totals.discountAmount, 100.00);
    expect(totals.taxableAmount, 900.00);
    expect(totals.taxAmount, 74.25);
    expect(totals.grandTotal, 974.25);
    expect(totals.internalCostTotal, 600.00);
    expect(totals.grossProfit, 300.00);
    expect(totals.grossMarginPercent, 33.3);
  });

  test('yields 0.0 margin safely when 100% discount leaves zero revenue', () {
    final totals = calculator(
      items: [item(price: 200, cost: 80)],
      discountPercent: 100,
      taxPercent: 8.25,
    );
    expect(totals.taxableAmount, 0.0);
    expect(totals.grandTotal, 0.0);
    expect(totals.grossMarginPercent, 0.0);
  });

  test('throws QuoteEmptyItemsError when allowEmptyItems is false', () {
    expect(
      () => calculator(
        items: const [],
        discountPercent: 0,
        taxPercent: 8.25,
        allowEmptyItems: false,
      ),
      throwsA(isA<QuoteEmptyItemsError>()),
    );
  });

  test('throws QuoteInvalidDiscountError for out-of-range discounts', () {
    expect(
      () => calculator(items: [item()], discountPercent: -1, taxPercent: 0),
      throwsA(isA<QuoteInvalidDiscountError>()),
    );
    expect(
      () => calculator(items: [item()], discountPercent: 101, taxPercent: 0),
      throwsA(isA<QuoteInvalidDiscountError>()),
    );
  });

  test('throws QuoteInvalidTaxError for out-of-range tax rates', () {
    expect(
      () => calculator(items: [item()], discountPercent: 0, taxPercent: -0.1),
      throwsA(isA<QuoteInvalidTaxError>()),
    );
    expect(
      () => calculator(items: [item()], discountPercent: 0, taxPercent: 50.1),
      throwsA(isA<QuoteInvalidTaxError>()),
    );
  });

  test('throws QuoteInvalidQuantityError for non-positive quantities', () {
    expect(
      () => calculator(
        items: [item(qty: 0)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidQuantityError>()),
    );
    expect(
      () => calculator(
        items: [item(qty: -2)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidQuantityError>()),
    );
  });

  test('throws QuoteInvalidPriceError for negative sell price or cost', () {
    expect(
      () => calculator(
        items: [item(price: -1)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidPriceError>()),
    );
    expect(
      () => calculator(
        items: [item(cost: -5)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidPriceError>()),
    );
  });

  test('rejects Infinity, NaN, excessive quantities, excessive prices, and >200 items', () {
    expect(
      () => calculator(
        items: [item(price: double.infinity)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidPriceError>()),
    );
    expect(
      () => calculator(
        items: [item(cost: double.nan)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidPriceError>()),
    );
    expect(
      () => calculator(
        items: [item(price: 10000001.0)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidPriceError>()),
    );
    expect(
      () => calculator(
        items: [item(qty: 10001)],
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidQuantityError>()),
    );
    expect(
      () => calculator(
        items: [item()],
        discountPercent: double.infinity,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteInvalidDiscountError>()),
    );
    expect(
      () => calculator(
        items: [item()],
        discountPercent: 0,
        taxPercent: double.nan,
      ),
      throwsA(isA<QuoteInvalidTaxError>()),
    );
    expect(
      () => calculator(
        items: List<QuoteLineItemEntity>.generate(201, (_) => item()),
        discountPercent: 0,
        taxPercent: 0,
      ),
      throwsA(isA<QuoteLineItemLimitError>()),
    );
  });
}
