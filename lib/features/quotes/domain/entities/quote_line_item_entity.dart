import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/utils/currency_formatter.dart';
import 'quote_line_item_category.dart';

/// Individual priced row inside a quote.
///
/// [unitCost] is strictly internal and must never appear in customer-facing
/// previews, copied text summaries, or generated PDF documents.
@immutable
final class QuoteLineItemEntity extends Equatable {
  const QuoteLineItemEntity({
    required this.id,
    required this.category,
    this.sourceSku,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.unitCost,
  });

  final String id;
  final QuoteLineItemCategory category;
  final String? sourceSku;
  final String description;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double unitCost;

  double get lineTotal => CurrencyFormatter.fromCents(
    (quantity * CurrencyFormatter.toCents(unitPrice)).round(),
  );

  double get lineCost => CurrencyFormatter.fromCents(
    (quantity * CurrencyFormatter.toCents(unitCost)).round(),
  );

  QuoteLineItemEntity copyWith({
    QuoteLineItemCategory? category,
    String? sourceSku,
    String? description,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? unitCost,
  }) {
    return QuoteLineItemEntity(
      id: id,
      category: category ?? this.category,
      sourceSku: sourceSku ?? this.sourceSku,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    category,
    sourceSku,
    description,
    quantity,
    unit,
    unitPrice,
    unitCost,
  ];
}
