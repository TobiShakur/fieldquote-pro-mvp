import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/quote_status.dart';

/// Horizontal status filter chip rail with live counts and subtle trailing fade.
class QuoteFilterRail extends StatelessWidget {
  const QuoteFilterRail({
    super.key,
    required this.activeFilter,
    required this.statusCounts,
    required this.onSelect,
  });

  final QuoteStatus? activeFilter;
  final Map<QuoteStatus?, int> statusCounts;
  final ValueChanged<QuoteStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    const options = <QuoteStatus?>[
      null,
      QuoteStatus.draft,
      QuoteStatus.sent,
      QuoteStatus.approved,
      QuoteStatus.declined,
    ];

    return SizedBox(
      height: AppSpacing.minTouchTarget,
      child: Stack(
        children: [
          ListView.separated(
            padding: const EdgeInsets.only(
              left: AppSpacing.s16,
              right: AppSpacing.s24,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: options.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
            itemBuilder: (context, index) {
              final status = options[index];
              final selected = activeFilter == status;
              final label = status == null ? 'All' : status.label;
              final count = statusCounts[status] ?? 0;

              return Semantics(
                selected: selected,
                button: true,
                label: '$label quotes, $count',
                child: InkWell(
                  onTap: () => onSelect(status),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  child: SizedBox(
                    height: AppSpacing.minTouchTarget,
                    child: Center(
                      child: AnimatedContainer(
                        duration: AppSpacing.filterDuration,
                        curve: AppSpacing.motionCurve,
                        constraints: const BoxConstraints(minHeight: 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.inset,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusControl),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w500,
                                color: selected
                                    ? AppColors.surface
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$count',
                              style: AppTextStyles.meta.copyWith(
                                color: selected
                                    ? AppColors.inset
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // 16dp trailing scroll fade matching #F7F6F2 ground so chips never hard-clip mid-letter.
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: 16,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[
                      AppColors.ground.withValues(alpha: 0),
                      AppColors.ground,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
