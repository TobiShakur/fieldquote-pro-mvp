import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../entities/quote_line_item_entity.dart';
import '../entities/quote_totals_entity.dart';
import '../errors/quotes_error.dart';

/// Computes exact integer-cent subtotal, discount, tax, total, and internal margin.
final class CalculateQuoteTotalsUseCase {
  const CalculateQuoteTotalsUseCase();

  QuoteTotalsEntity call({
    required List<QuoteLineItemEntity> items,
    required double discountPercent,
    required double taxPercent,
    bool allowEmptyItems = true,
  }) {
    if (!DomainBounds.isFiniteInRange(discountPercent, min: 0, max: 100)) {
      throw const QuoteInvalidDiscountError();
    }
    if (!DomainBounds.isFiniteInRange(taxPercent, min: 0, max: 50)) {
      throw const QuoteInvalidTaxError();
    }
    if (!allowEmptyItems && items.isEmpty) {
      throw const QuoteEmptyItemsError();
    }
    if (items.length > DomainBounds.maxLineItems) {
      throw const QuoteLineItemLimitError();
    }

    var subtotalCents = 0;
    var costCents = 0;
    for (final item in items) {
      if (!item.quantity.isFinite ||
          item.quantity <= 0 ||
          item.quantity > DomainBounds.maxQuantity) {
        throw const QuoteInvalidQuantityError();
      }
      if (!DomainBounds.isFiniteInRange(
            item.unitPrice,
            min: 0,
            max: DomainBounds.maxUnitAmount,
          ) ||
          !DomainBounds.isFiniteInRange(
            item.unitCost,
            min: 0,
            max: DomainBounds.maxUnitAmount,
          )) {
        throw const QuoteInvalidPriceError();
      }
      final unitPriceCents = CurrencyFormatter.toCents(item.unitPrice);
      final unitCostCents = CurrencyFormatter.toCents(item.unitCost);
      final lineSubScaled = (item.quantity * unitPriceCents).roundToDouble();
      final lineCostScaled = (item.quantity * unitCostCents).roundToDouble();
      if (!lineSubScaled.isFinite ||
          !lineCostScaled.isFinite ||
          subtotalCents + lineSubScaled > DomainBounds.maxAccumulatedCents ||
          costCents + lineCostScaled > DomainBounds.maxAccumulatedCents) {
        throw const QuoteInvalidPriceError();
      }
      subtotalCents += lineSubScaled.toInt();
      costCents += lineCostScaled.toInt();
    }

    final discountCents = (subtotalCents * discountPercent / 100.0).round();
    final taxableCents = subtotalCents - discountCents;
    final taxCents = (taxableCents * taxPercent / 100.0).round();
    final grandTotalCents = taxableCents + taxCents;
    if (grandTotalCents > DomainBounds.maxAccumulatedCents) {
      throw const QuoteInvalidPriceError();
    }
    final profitCents = taxableCents - costCents;
    final marginPercent = taxableCents <= 0
        ? 0.0
        : ((profitCents / taxableCents) * 1000).round() / 10.0;

    return QuoteTotalsEntity(
      subtotal: CurrencyFormatter.fromCents(subtotalCents),
      discountAmount: CurrencyFormatter.fromCents(discountCents),
      taxableAmount: CurrencyFormatter.fromCents(taxableCents),
      taxAmount: CurrencyFormatter.fromCents(taxCents),
      grandTotal: CurrencyFormatter.fromCents(grandTotalCents),
      internalCostTotal: CurrencyFormatter.fromCents(costCents),
      grossProfit: CurrencyFormatter.fromCents(profitCents),
      grossMarginPercent: marginPercent.isFinite ? marginPercent : 0.0,
    );
  }
}
