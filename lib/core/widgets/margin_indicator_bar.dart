import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency_formatter.dart';

/// Signature 4px drafting bar encoding gross margin against a target tick.
class MarginIndicatorBar extends StatelessWidget {
  const MarginIndicatorBar({
    super.key,
    required this.marginPercent,
    this.targetPercent = 35.0,
    this.barWidth = 64,
    this.showHealthLabel = false,
    this.expandBar = false,
    this.trailingDetail,
  });

  final double marginPercent;
  final double targetPercent;
  final double barWidth;
  final bool showHealthLabel;
  final bool expandBar;
  final String? trailingDetail;

  @override
  Widget build(BuildContext context) {
    final safeMargin = marginPercent.isFinite ? marginPercent : 0.0;
    final safeTarget = targetPercent.isFinite ? targetPercent : 35.0;
    final isHealthy = safeMargin >= safeTarget;
    final isTight = safeMargin >= 20 && safeMargin < safeTarget;

    final Color barColor = isHealthy
        ? AppColors.statusApproved
        : isTight
        ? AppColors.statusPending
        : AppColors.statusDeclined;

    final Color textColor = isHealthy
        ? AppColors.statusApprovedInk
        : isTight
        ? AppColors.statusPendingInk
        : AppColors.statusDeclinedInk;

    final String healthWord = isHealthy
        ? 'Healthy'
        : isTight
        ? 'Tight'
        : 'Low';

    final clampedFill = (safeMargin / 100.0).clamp(0.0, 1.0);
    final clampedTick = (safeTarget / 100.0).clamp(0.05, 0.95);
    final percentText = CurrencyFormatter.formatPercent(
      safeMargin,
      maxDecimals: 0,
    );
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final track = LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = expandBar ? constraints.maxWidth : barWidth;
        final safeWidth = totalWidth.isFinite && totalWidth > 0
            ? totalWidth
            : barWidth;
        return SizedBox(
          width: safeWidth,
          height: 10,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: safeWidth,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.marginTrack,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              AnimatedContainer(
                duration: disableAnim ? Duration.zero : AppSpacing.barDuration,
                curve: AppSpacing.motionCurve,
                width: safeWidth * clampedFill,
                height: 4,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Positioned(
                left: (safeWidth * clampedTick) - 0.5,
                child: Container(
                  width: 1,
                  height: 8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );

    final semanticLabel =
        'Gross margin ${marginPercent.round()} percent, $healthWord, target ${targetPercent.round()} percent';

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: expandBar ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (expandBar) Expanded(child: track) else track,
          const SizedBox(width: AppSpacing.s8),
          if (expandBar)
            Flexible(
              flex: 2,
              child: Text(
                showHealthLabel
                    ? '$percentText · $healthWord${trailingDetail != null ? ' ($trailingDetail)' : ''}'
                    : percentText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.metaMedium.copyWith(color: textColor),
              ),
            )
          else
            Text(
              showHealthLabel
                  ? '$percentText · $healthWord${trailingDetail != null ? ' ($trailingDetail)' : ''}'
                  : percentText,
              style: AppTextStyles.metaMedium.copyWith(color: textColor),
            ),
        ],
      ),
    );
  }
}
