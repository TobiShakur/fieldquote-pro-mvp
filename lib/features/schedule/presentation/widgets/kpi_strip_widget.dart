import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../domain/entities/dashboard_kpis_entity.dart';

/// Three-column executive KPI summary container with vertical hairline dividers.
///
/// Uses whole-dollar USD consistently across the strip (zero sparklines).
class KpiStripWidget extends StatelessWidget {
  const KpiStripWidget({
    super.key,
    required this.kpis,
    this.isLoading = false,
  });

  final DashboardKpisEntity? kpis;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading && kpis == null) {
      return ArchitecturalCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16,
        ),
        child: Semantics(
          liveRegion: true,
          label: 'Loading dashboard metrics',
          child: Row(
            children: List<Widget>.generate(3, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : AppSpacing.s12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.inset,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Container(
                        width: 80,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.inset,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Container(
                        width: 72,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.inset,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      );
    }

    final data = kpis;
    final openPipeline =
        data == null ? '\$0' : CurrencyFormatter.formatUsdWhole(data.openPipeline);
    final openDetail = data == null
        ? '0 sent · 0 draft'
        : '${data.sentCount} sent · ${data.draftCount} draft';
    final winRate = data == null
        ? '0%'
        : CurrencyFormatter.formatPercent(data.winRatePercent, maxDecimals: 0);
    final winDetail = data == null
        ? '0 won · 0 lost'
        : '${data.approvedCount} won · ${data.declinedCount} lost';
    final jobsToday = data == null ? '0' : '${data.jobsTodayCount}';
    final jobsDetail = data == null
        ? '0 completed'
        : '${data.jobsTodayCompletedCount} completed';

    return ArchitecturalCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s16,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 14,
              child: _KpiCell(
                label: 'Open pipeline',
                value: openPipeline,
                detail: openDetail,
                isLead: true,
              ),
            ),
            const VerticalDivider(
              width: AppSpacing.s16,
              thickness: 1,
              color: AppColors.hairline,
            ),
            Expanded(
              flex: 8,
              child: _KpiCell(
                label: 'Win rate',
                value: winRate,
                detail: winDetail,
              ),
            ),
            const VerticalDivider(
              width: AppSpacing.s16,
              thickness: 1,
              color: AppColors.hairline,
            ),
            Expanded(
              flex: 8,
              child: _KpiCell(
                label: 'Jobs today',
                value: jobsToday,
                detail: jobsDetail,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCell extends StatelessWidget {
  const _KpiCell({
    required this.label,
    required this.value,
    required this.detail,
    this.isLead = false,
  });

  final String label;
  final String value;
  final String detail;
  final bool isLead;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label, $value, $detail',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.s4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: isLead
                  ? AppTextStyles.displayKpiLead
                  : AppTextStyles.kpiValue,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
