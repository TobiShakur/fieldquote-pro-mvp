import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../catalog/domain/entities/catalog_item_entity.dart';

/// One-tap Pricebook picker modal inserting independent snapshots into a draft quote.
class PricebookPickerSheet extends StatelessWidget {
  const PricebookPickerSheet({
    super.key,
    required this.items,
  });

  final List<CatalogItemEntity> items;

  static Future<CatalogItemEntity?> show(
    BuildContext context, {
    required List<CatalogItemEntity> items,
  }) {
    return showModalBottomSheet<CatalogItemEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => PricebookPickerSheet(items: items),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          const SizedBox(height: AppSpacing.s8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.dragHandle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s4,
            ),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Close pricebook picker',
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTouchTarget,
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Insert from pricebook',
                    style: AppTextStyles.sheetTitle,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: AppSpacing.minTouchTarget),
              ],
            ),
          ),
          const Divider(color: AppColors.hairline),
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: AppColors.hairline, height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return Semantics(
                  button: true,
                  label: 'Insert ${item.name}, ${CurrencyFormatter.formatUsd(item.unitPrice)}',
                  child: ListTile(
                    onTap: () => Navigator.of(context).pop(item),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s4,
                    ),
                    title: Row(
                      children: [
                        Text(
                          item.sku,
                          style: AppTextStyles.monoRef.copyWith(
                            color: AppColors.accentPressed,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            item.name,
                            style: AppTextStyles.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      '${item.category.label} · per ${item.unit}',
                      style: AppTextStyles.meta,
                    ),
                    trailing: Text(
                      CurrencyFormatter.formatUsd(item.unitPrice),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontFeatures: AppTextStyles.tabular,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
