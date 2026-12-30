import '../../../../core/utils/domain_bounds.dart';
import '../../../quotes/domain/entities/quote_line_item_category.dart';
import '../../domain/entities/catalog_item_entity.dart';

/// Null-safe DTO for [CatalogItemEntity].
final class CatalogItemDto {
  const CatalogItemDto({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.unitPrice,
    required this.unitCost,
  });

  factory CatalogItemDto.fromMap(Map<String, dynamic> map) {
    final categoryWire =
        map['category'] is String ? map['category'] as String : null;
    return CatalogItemDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      sku: DomainBounds.safeString(
        map['sku'],
        maxLength: DomainBounds.maxSkuLength,
      ),
      name: DomainBounds.safeString(
        map['name'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      category: QuoteLineItemCategory.fromWire(categoryWire),
      unit: DomainBounds.safeString(
        map['unit'],
        fallback: 'ea',
        maxLength: DomainBounds.maxUnitLength,
      ),
      unitPrice: DomainBounds.safeFiniteDouble(
        map['unitPrice'],
        fallback: 0.0,
        min: 0.0,
        max: DomainBounds.maxUnitAmount,
      ),
      unitCost: DomainBounds.safeFiniteDouble(
        map['unitCost'],
        fallback: 0.0,
        min: 0.0,
        max: DomainBounds.maxUnitAmount,
      ),
    );
  }

  factory CatalogItemDto.fromEntity(CatalogItemEntity entity) {
    return CatalogItemDto(
      id: entity.id,
      sku: entity.sku,
      name: entity.name,
      category: entity.category,
      unit: entity.unit,
      unitPrice: entity.unitPrice,
      unitCost: entity.unitCost,
    );
  }

  final String id;
  final String sku;
  final String name;
  final QuoteLineItemCategory category;
  final String unit;
  final double unitPrice;
  final double unitCost;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'sku': sku,
    'name': name,
    'category': category.name,
    'unit': unit,
    'unitPrice': unitPrice,
    'unitCost': unitCost,
  };

  CatalogItemEntity toEntity() => CatalogItemEntity(
    id: id,
    sku: sku,
    name: name,
    category: category,
    unit: unit,
    unitPrice: unitPrice,
    unitCost: unitCost,
  );
}
