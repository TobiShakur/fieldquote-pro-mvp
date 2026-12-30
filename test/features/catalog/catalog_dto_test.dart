import 'package:fieldquote_pro_mvp/features/catalog/data/models/business_profile_dto.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/models/catalog_item_dto.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CatalogItemDto and BusinessProfileDto round-trip cleanly with safe defaults', () {
    final itemFallback = CatalogItemDto.fromMap(const {'category': 'invalid'});
    expect(itemFallback.category, QuoteLineItemCategory.labor);
    expect(itemFallback.unitPrice, 0.0);

    const item = CatalogItemDto(
      id: 'cat-1',
      sku: 'EQP-201',
      name: '5-Ton RTU',
      category: QuoteLineItemCategory.equipment,
      unit: 'ea',
      unitPrice: 4850,
      unitCost: 3280,
    );
    expect(CatalogItemDto.fromMap(item.toMap()).toEntity(), item.toEntity());

    final profileFallback = BusinessProfileDto.fromMap(const {});
    expect(profileFallback.defaultTaxPercent, 8.25);
    expect(profileFallback.defaultValidUntilDays, 14);
    expect(profileFallback.targetMarginPercent, 35.0);

    const profile = BusinessProfileDto(
      companyName: 'Ridgeway Mechanical',
      tradeTagline: 'HVAC',
      licenseNumber: 'TX-TACLA-1048291',
      email: 'a@b.com',
      phone: '555-0100',
      address: '840 Congress Ave',
      defaultTaxPercent: 9.0,
      defaultValidUntilDays: 30,
      paymentTerms: 'Net 30.',
      targetMarginPercent: 40.0,
    );
    expect(
      BusinessProfileDto.fromMap(profile.toMap()).toEntity(),
      profile.toEntity(),
    );

    final badItem = CatalogItemDto.fromMap(const <String, dynamic>{
      'sku': 42,
      'unitPrice': double.infinity,
      'unitCost': double.nan,
    });
    expect(badItem.sku, '');
    expect(badItem.unitPrice, 0.0);
    expect(badItem.unitCost, 0.0);

    final badProfile = BusinessProfileDto.fromMap(const <String, dynamic>{
      'defaultTaxPercent': double.nan,
      'defaultValidUntilDays': 9999,
      'targetMarginPercent': double.infinity,
    });
    expect(badProfile.defaultTaxPercent, 8.25);
    expect(badProfile.defaultValidUntilDays, 365);
    expect(badProfile.targetMarginPercent, 35.0);
  });
}
