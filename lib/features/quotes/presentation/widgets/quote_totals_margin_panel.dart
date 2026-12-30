import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/margin_indicator_bar.dart';
import '../../domain/entities/quote_totals_entity.dart';

/// Compact sticky Quote Builder calculation footer (`~168–176dp`) displaying
/// customer totals, internal-only margin bar, and Save/Preview PDF actions.
class QuoteTotalsMarginPanel extends StatelessWidget {
  const QuoteTotalsMarginPanel({
    super.key,
    required this.totals,
    required this.discountPercent,
    required this.taxPercent,
    required this.targetMarginPercent,
    required this.isSaving,
    required this.onSave,
    required this.onPreviewPdf,
  });

  final QuoteTotalsEntity totals;
  final double discountPercent;
  final double taxPercent;
  final double targetMarginPercent;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onPreviewPdf;

  @override
  Widget build(BuildContext context) {
    final safeDiscount = discountPercent >= 0 ? discountPercent : 0.0;
    final safeTax = taxPercent >= 0 ? taxPercent : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        10,
        AppSpacing.s16,
        AppSpacing.s12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.paperBand,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LedgerLine(
              label: 'Subtotal',
              amount: CurrencyFormatter.formatUsd(totals.subtotal),
            ),
            if (safeDiscount > 0) ...[
              const SizedBox(height: 1),
              _LedgerLine(
                label:
                    'Discount (${CurrencyFormatter.formatPercent(safeDiscount, maxDecimals: 2)})',
                amount: '-${CurrencyFormatter.formatUsd(totals.discountAmount)}',
              ),
            ],
            const SizedBox(height: 1),
            _LedgerLine(
              label:
                  'Tax (${CurrencyFormatter.formatPercent(safeTax, maxDecimals: 2)})',
              amount: CurrencyFormatter.formatUsd(totals.taxAmount),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatUsd(totals.grandTotal),
                  style: AppTextStyles.kpiValue.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Internal-only compact margin strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Internal margin (excluded from PDF)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.meta.copyWith(fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        'Cost ${CurrencyFormatter.formatUsd(totals.internalCostTotal)}',
                        style: AppTextStyles.meta.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  MarginIndicatorBar(
                    marginPercent: totals.grossMarginPercent,
                    targetPercent: targetMarginPercent,
                    showHealthLabel: true,
                    expandBar: true,
                    trailingDetail:
                        '${CurrencyFormatter.formatUsd(totals.grossProfit)} profit',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FieldButton.secondary(
                    label: 'Save draft',
                    compact: true,
                    onPressed: isSaving ? null : onSave,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: FieldButton.primary(
                    label: 'Preview PDF',
                    compact: true,
                    icon: Icons.visibility_outlined,
                    isLoading: isSaving,
                    onPressed: onPreviewPdf,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerLine extends StatelessWidget {
  const _LedgerLine({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.meta.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          amount,
          style: AppTextStyles.metaMedium.copyWith(
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
      ],
    );
  }
}
