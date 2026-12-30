import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/margin_indicator_bar.dart';
import '../../domain/entities/catalog_item_entity.dart';

/// Pricebook row displaying mono SKU, fixed 2-decimal unit price, cost, margin bar,
/// and quick actions (`Use in quote`, `Edit`, `Delete`).
class CatalogItemCard extends StatelessWidget {
  const CatalogItemCard({
    super.key,
    required this.item,
    required this.targetMarginPercent,
    required this.onEdit,
    required this.onDelete,
    required this.onUseInQuote,
  });

  final CatalogItemEntity item;
  final double targetMarginPercent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onUseInQuote;

  @override
  Widget build(BuildContext context) {
    final unitPrice = CurrencyFormatter.formatUsd(item.unitPrice);
    final unitCost = CurrencyFormatter.formatUsd(item.unitCost);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.sku,
                      style: AppTextStyles.monoId
                          .copyWith(color: AppColors.accentPressed),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inset,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPaper),
                      ),
                      child: Text(
                        item.category.label,
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                unitPrice,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            item.name,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Cost $unitCost · per ${item.unit}',
            style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: MarginIndicatorBar(
                  marginPercent: item.unitMarginPercent,
                  targetPercent: targetMarginPercent,
                ),
              ),
              Semantics(
                button: true,
                label: 'Use ${item.name} in new quote',
                child: TextButton.icon(
                  onPressed: onUseInQuote,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AppSpacing.minTouchTarget,
                      AppSpacing.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    foregroundColor: AppColors.accent,
                    textStyle: AppTextStyles.metaMedium,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Quote'),
                ),
              ),
              Semantics(
                button: true,
                label: 'Edit ${item.name}',
                child: IconButton(
                  onPressed: onEdit,
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTouchTarget,
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  icon: const Icon(
                    Icons.edit_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Delete ${item.name}',
                child: IconButton(
                  onPressed: onDelete,
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTouchTarget,
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
