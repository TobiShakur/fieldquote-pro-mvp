import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/utils/domain_bounds.dart';
import '../../../quotes/domain/entities/quote_line_item_category.dart';

/// Reusable flat-rate pricebook entry with SKU, unit price, and internal cost.
@immutable
final class CatalogItemEntity extends Equatable {
  const CatalogItemEntity({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.unitPrice,
    required this.unitCost,
  });

  final String id;
  final String sku;
  final String name;
  final QuoteLineItemCategory category;
  final String unit;
  final double unitPrice;
  final double unitCost;

  double get unitMarginPercent => DomainBounds.computeGrossMarginPercent(
    sell: unitPrice,
    cost: unitCost,
  );

  CatalogItemEntity copyWith({
    String? id,
    String? sku,
    String? name,
    QuoteLineItemCategory? category,
    String? unit,
    double? unitPrice,
    double? unitCost,
  }) {
    return CatalogItemEntity(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    sku,
    name,
    category,
    unit,
    unitPrice,
    unitCost,
  ];
}
