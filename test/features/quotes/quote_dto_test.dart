import 'package:fieldquote_pro_mvp/features/quotes/data/models/quote_dto.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/models/quote_line_item_dto.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('QuoteLineItemDto round-trips cleanly and defaults negative/null fields', () {
    final fallback = QuoteLineItemDto.fromMap(const {
      'category': 'bad_cat',
      'quantity': 0,
      'unitPrice': -10,
      'unitCost': -5,
    });
    expect(fallback.category, QuoteLineItemCategory.labor);
    expect(fallback.quantity, 1.0);
    expect(fallback.unitPrice, 0.0);
    expect(fallback.unitCost, 0.0);

    const dto = QuoteLineItemDto(
      id: 'li-1',
      category: QuoteLineItemCategory.equipment,
      sourceSku: 'EQP-201',
      description: '5-Ton Unit',
      quantity: 2,
      unit: 'ea',
      unitPrice: 4850,
      unitCost: 3280,
    );
    expect(QuoteLineItemDto.fromMap(dto.toMap()).toEntity(), dto.toEntity());
  });

  test('QuoteDto round-trips cleanly and hydrates synchronized totals', () {
    final now = DateTime(2028, 3, 15, 10, 0);
    final dto = QuoteDto(
      id: 'q-1',
      quoteNumber: 'FQ-2050',
      clientId: 'cli-1',
      clientName: 'Northgate',
      title: 'Panel retrofit',
      siteAddress: '100 Congress Ave',
      status: QuoteStatus.sent,
      items: const [
        QuoteLineItemDto(
          id: 'li-1',
          category: QuoteLineItemCategory.labor,
          description: 'Labor',
          quantity: 2,
          unit: 'hr',
          unitPrice: 150,
          unitCost: 60,
        ),
      ],
      discountPercent: 0,
      taxPercent: 10,
      validUntilDays: 14,
      issuedAt: now,
      updatedAt: now,
      notes: 'Net 15.',
    );

    final restored = QuoteDto.fromMap(dto.toMap(), fallbackNow: now).toEntity();
    expect(restored.totals.subtotal, 300.0);
    expect(restored.totals.taxAmount, 30.0);
    expect(restored.totals.grandTotal, 330.0);
    expect(restored.totals.grossProfit, 180.0);
  });

  test('QuoteDto and QuoteLineItemDto tolerate malformed types, Infinity, NaN, and cap items at 200', () {
    final now = DateTime(2028, 3, 15, 10, 0);
    final malformed = QuoteDto.fromMap(
      <String, dynamic>{
        'id': 123,
        'quoteNumber': true,
        'status': 404,
        'items': 'not-a-list',
        'discountPercent': double.infinity,
        'taxPercent': double.nan,
        'validUntilDays': 'soon',
      },
      fallbackNow: now,
    );
    expect(malformed.id, '');
    expect(malformed.quoteNumber, 'FQ-0000');
    expect(malformed.items, isEmpty);
    expect(malformed.discountPercent, 0.0);
    expect(malformed.taxPercent, 8.25);
    expect(malformed.validUntilDays, 14);

    final badItem = QuoteLineItemDto.fromMap(const <String, dynamic>{
      'category': 99,
      'quantity': double.infinity,
      'unitPrice': double.nan,
      'unitCost': 999999999.0,
    });
    expect(badItem.category, QuoteLineItemCategory.labor);
    expect(badItem.quantity, 1.0);
    expect(badItem.unitPrice, 0.0);
    expect(badItem.unitCost, 10000000.0);

    final capped = QuoteDto.fromMap(<String, dynamic>{
      'items': List<Map<String, dynamic>>.generate(
        250,
        (i) => <String, dynamic>{'id': 'li-$i', 'quantity': 1, 'unitPrice': 10},
      ),
    });
    expect(capped.items.length, 200);
  });
}
