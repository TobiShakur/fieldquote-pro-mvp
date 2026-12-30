import 'package:fieldquote_pro_mvp/features/catalog/domain/entities/business_profile_entity.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/entities/catalog_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/errors/catalog_error.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/usecases/validate_business_profile_usecase.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/usecases/validate_catalog_item_usecase.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const itemValidator = ValidateCatalogItemUseCase();
  const profileValidator = ValidateBusinessProfileUseCase();

  CatalogItemEntity makeItem({
    String id = 'cat-new',
    String sku = 'LAB-099',
    String name = 'Service Call',
    double price = 150,
    double cost = 60,
  }) => CatalogItemEntity(
    id: id,
    sku: sku,
    name: name,
    category: QuoteLineItemCategory.labor,
    unit: 'hr',
    unitPrice: price,
    unitCost: cost,
  );

  const validProfile = BusinessProfileEntity(
    companyName: 'Ridgeway Mechanical',
    tradeTagline: 'Commercial HVAC',
    licenseNumber: 'TX-TACLA-1048291',
    email: 'estimates@ridgewaymech.com',
    phone: '(512) 555-0148',
    address: '840 Congress Ave',
    defaultTaxPercent: 8.25,
    defaultValidUntilDays: 14,
    paymentTerms: 'Net 15.',
  );

  test('ValidateCatalogItemUseCase rejects duplicate SKU and allows self on edit', () {
    final existing = [makeItem(id: 'cat-1', sku: 'LAB-010')];
    expect(
      () => itemValidator(
        candidate: makeItem(id: 'cat-2', sku: 'lab-010'),
        existingItems: existing,
      ),
      throwsA(isA<CatalogDuplicateSkuError>()),
    );
    expect(
      () => itemValidator(
        candidate: makeItem(id: 'cat-1', sku: 'lab-010'),
        existingItems: existing,
        editingItemId: 'cat-1',
      ),
      returnsNormally,
    );
  });

  test('ValidateCatalogItemUseCase rejects negative pricing and blank fields', () {
    expect(
      () => itemValidator(candidate: makeItem(price: -1), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
    expect(
      () => itemValidator(candidate: makeItem(cost: -1), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
    expect(
      () => itemValidator(candidate: makeItem(sku: ''), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
    expect(
      () => itemValidator(candidate: makeItem(name: ''), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
  });

  test('ValidateBusinessProfileUseCase validates required fields and numeric bounds', () {
    expect(() => profileValidator(validProfile), returnsNormally);
    expect(
      () => profileValidator(validProfile.copyWith(companyName: '')),
      throwsA(isA<BusinessProfileValidationError>()),
    );
    expect(
      () => profileValidator(validProfile.copyWith(email: 'bad')),
      throwsA(isA<BusinessProfileValidationError>()),
    );
    expect(
      () => profileValidator(validProfile.copyWith(defaultTaxPercent: 51)),
      throwsA(isA<BusinessProfileValidationError>()),
    );
    expect(
      () => profileValidator(validProfile.copyWith(defaultValidUntilDays: 0)),
      throwsA(isA<BusinessProfileValidationError>()),
    );
    expect(
      () => profileValidator(validProfile.copyWith(defaultTaxPercent: double.nan)),
      throwsA(isA<BusinessProfileValidationError>()),
    );
    expect(
      () => profileValidator(validProfile.copyWith(targetMarginPercent: double.infinity)),
      throwsA(isA<BusinessProfileValidationError>()),
    );
  });

  test('ValidateCatalogItemUseCase rejects Infinity, NaN, and excessive amounts', () {
    expect(
      () => itemValidator(candidate: makeItem(price: double.infinity), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
    expect(
      () => itemValidator(candidate: makeItem(cost: double.nan), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
    expect(
      () => itemValidator(candidate: makeItem(price: 10000001.0), existingItems: const []),
      throwsA(isA<CatalogValidationError>()),
    );
  });
}
