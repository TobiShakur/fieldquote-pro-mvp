import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Deterministic monetary snapshot computed from quote items, discount, and tax.
@immutable
final class QuoteTotalsEntity extends Equatable {
  const QuoteTotalsEntity({
    required this.subtotal,
    required this.discountAmount,
    required this.taxableAmount,
    required this.taxAmount,
    required this.grandTotal,
    required this.internalCostTotal,
    required this.grossProfit,
    required this.grossMarginPercent,
  });

  static const QuoteTotalsEntity zero = QuoteTotalsEntity(
    subtotal: 0,
    discountAmount: 0,
    taxableAmount: 0,
    taxAmount: 0,
    grandTotal: 0,
    internalCostTotal: 0,
    grossProfit: 0,
    grossMarginPercent: 0,
  );

  final double subtotal;
  final double discountAmount;
  final double taxableAmount;
  final double taxAmount;
  final double grandTotal;
  final double internalCostTotal;
  final double grossProfit;
  final double grossMarginPercent;

  @override
  List<Object?> get props => <Object?>[
    subtotal,
    discountAmount,
    taxableAmount,
    taxAmount,
    grandTotal,
    internalCostTotal,
    grossProfit,
    grossMarginPercent,
  ];
}
