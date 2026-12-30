import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/quote_line_item_category.dart';
import '../../domain/entities/quote_line_item_entity.dart';

/// Null-safe DTO for [QuoteLineItemEntity].
final class QuoteLineItemDto {
  const QuoteLineItemDto({
    required this.id,
    required this.category,
    this.sourceSku,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.unitCost,
  });

  factory QuoteLineItemDto.fromMap(Map<String, dynamic> map) {
    final categoryWire =
        map['category'] is String ? map['category'] as String : null;
    final rawQty = DomainBounds.safeFiniteDouble(
      map['quantity'],
      fallback: 1.0,
      min: 0.0,
      max: DomainBounds.maxQuantity,
    );
    return QuoteLineItemDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      category: QuoteLineItemCategory.fromWire(categoryWire),
      sourceSku: map['sourceSku'] is String
          ? DomainBounds.safeString(
              map['sourceSku'],
              maxLength: DomainBounds.maxSkuLength,
            )
          : null,
      description: DomainBounds.safeString(
        map['description'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      quantity: rawQty <= 0 ? 1.0 : rawQty,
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

  factory QuoteLineItemDto.fromEntity(QuoteLineItemEntity entity) {
    return QuoteLineItemDto(
      id: entity.id,
      category: entity.category,
      sourceSku: entity.sourceSku,
      description: entity.description,
      quantity: entity.quantity,
      unit: entity.unit,
      unitPrice: entity.unitPrice,
      unitCost: entity.unitCost,
    );
  }

  final String id;
  final QuoteLineItemCategory category;
  final String? sourceSku;
  final String description;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double unitCost;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'category': category.name,
    'sourceSku': sourceSku,
    'description': description,
    'quantity': quantity,
    'unit': unit,
    'unitPrice': unitPrice,
    'unitCost': unitCost,
  };

  QuoteLineItemEntity toEntity() => QuoteLineItemEntity(
    id: id,
    category: category,
    sourceSku: sourceSku,
    description: description,
    quantity: quantity,
    unit: unit,
    unitPrice: unitPrice,
    unitCost: unitCost,
  );
}
