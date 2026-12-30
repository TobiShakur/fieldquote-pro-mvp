import '../../../../core/utils/domain_bounds.dart';
import '../entities/catalog_item_entity.dart';
import '../errors/catalog_error.dart';

/// Validates pricebook item required fields, finite bounded prices, and unique SKU.
final class ValidateCatalogItemUseCase {
  const ValidateCatalogItemUseCase();

  void call({
    required CatalogItemEntity candidate,
    required List<CatalogItemEntity> existingItems,
    String? editingItemId,
  }) {
    final sku = candidate.sku.trim();
    final name = candidate.name.trim();
    final unit = candidate.unit.trim();

    if (sku.isEmpty || sku.length > DomainBounds.maxSkuLength) {
      throw const CatalogValidationError(
        'Enter a unique SKU code (up to 40 characters).',
      );
    }
    if (name.isEmpty || name.length > DomainBounds.maxShortTextLength) {
      throw const CatalogValidationError(
        'Enter a name for this item (up to 120 characters).',
      );
    }
    if (unit.isEmpty || unit.length > DomainBounds.maxUnitLength) {
      throw const CatalogValidationError(
        'Enter a billing unit such as hr, ea, kit, or lot (up to 24 characters).',
      );
    }
    if (!DomainBounds.isFiniteInRange(
      candidate.unitPrice,
      min: 0,
      max: DomainBounds.maxUnitAmount,
    )) {
      throw const CatalogValidationError(
        'Unit price must be between \$0.00 and \$10,000,000.00.',
      );
    }
    if (!DomainBounds.isFiniteInRange(
      candidate.unitCost,
      min: 0,
      max: DomainBounds.maxUnitAmount,
    )) {
      throw const CatalogValidationError(
        'Internal unit cost must be between \$0.00 and \$10,000,000.00.',
      );
    }

    final normalizedSku = sku.toLowerCase();
    final hasDuplicate = existingItems.any(
      (item) =>
          item.id != editingItemId &&
          item.sku.trim().toLowerCase() == normalizedSku,
    );
    if (hasDuplicate) {
      throw CatalogDuplicateSkuError(sku);
    }
  }
}
