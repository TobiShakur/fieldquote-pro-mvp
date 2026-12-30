import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_status.dart';
import 'job_checklist_tile.dart';

/// Chronological job card plotted along the continuous drafting timeline rail.
class JobTimelineCard extends StatelessWidget {
  const JobTimelineCard({
    super.key,
    required this.job,
    required this.referenceNow,
    required this.isExpanded,
    required this.isUpdating,
    required this.showTopRail,
    required this.showBottomRail,
    required this.onToggleExpand,
    required this.onProgressStatus,
    required this.onToggleChecklist,
    this.onOpenQuote,
  });

  final JobEntity job;
  final DateTime referenceNow;
  final bool isExpanded;
  final bool isUpdating;
  final bool showTopRail;
  final bool showBottomRail;
  final VoidCallback onToggleExpand;
  final ValueChanged<JobStatus> onProgressStatus;
  final ValueChanged<String> onToggleChecklist;
  final ValueChanged<String>? onOpenQuote;

  @override
  Widget build(BuildContext context) {
    final isActive = job.status == JobStatus.inProgress;
    final isDone = job.status == JobStatus.completed;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final timeLabel = DateFormatter.formatTime24(job.scheduledStart);
    final dayLabel = DateFormatter.formatRelativeDay(
      job.scheduledStart,
      referenceNow,
    );
    final timeRange = DateFormatter.formatTimeRange(
      job.scheduledStart,
      job.durationMinutes,
    );

    final Color dotColor = isActive
        ? AppColors.accent
        : isDone
        ? AppColors.statusApproved
        : AppColors.surface;
    final Color dotBorderColor = isActive
        ? AppColors.accent
        : isDone
        ? AppColors.statusApproved
        : AppColors.borderMuted;

    final nextStatus = job.nextStatus;
    final actionLabel = switch (nextStatus) {
      JobStatus.inProgress => 'Start job',
      JobStatus.completed => 'Mark completed',
      _ => null,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Time label column
          SizedBox(
            width: 48,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeLabel,
                    style: AppTextStyles.metaMedium.copyWith(
                      color: isActive
                          ? AppColors.accentPressed
                          : AppColors.textPrimary,
                    ),
                  ),
                  if (!DateFormatter.isSameDay(job.scheduledStart, referenceNow))
                    Text(
                      dayLabel == 'Tomorrow'
                          ? 'Tmrw'
                          : DateFormatter.formatShortDate(job.scheduledStart),
                      style: AppTextStyles.meta.copyWith(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    )
                  else if (isActive)
                    Text(
                      'Now',
                      style: AppTextStyles.metaMedium.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Continuous drafting rail + status marker dot + active Now tick
          SizedBox(
            width: 24,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: 18,
                      child: showTopRail
                          ? Container(width: 2, color: AppColors.hairline)
                          : null,
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: dotBorderColor, width: 2),
                      ),
                    ),
                    Expanded(
                      child: showBottomRail
                          ? Container(width: 2, color: AppColors.hairline)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                if (isActive)
                  Positioned(
                    top: 22,
                    left: 12,
                    right: 0,
                    child: Container(
                      height: 2,
                      color: AppColors.accent,
                    ),
                  ),
              ],
            ),
          ),

          // Main card surface
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: Semantics(
                label:
                    '$dayLabel $timeLabel, ${job.clientName}, ${job.title}, ${job.status.label}',
                child: Container(
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accentTintSoft : AppColors.surface,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusCardLarge),
                    border: Border.all(
                      color: isActive
                          ? AppColors.accent.withValues(alpha: 0.45)
                          : AppColors.hairline,
                    ),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: AppColors.shadowCard,
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusCardLarge),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onToggleExpand,
                        child: Container(
                          decoration: isActive
                              ? const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: AppColors.accent,
                                      width: 3,
                                    ),
                                  ),
                                )
                              : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      job.clientName,
                                      style: AppTextStyles.bodyMedium,
                                      maxLines: isExpanded ? 2 : 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  StatusBadge.fromJobStatus(job.status),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                job.title,
                                maxLines: isExpanded ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 15,
                                    color: AppColors.iconMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      job.serviceAddress,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.meta.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: AppSpacing.s8,
                                runSpacing: AppSpacing.s4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '$timeRange · ${job.completedChecklistCount}/${job.totalChecklistCount} tasks',
                                    style: AppTextStyles.meta.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  if (job.quoteNumber != null &&
                                      job.quoteId != null)
                                    InkWell(
                                      onTap: onOpenQuote == null
                                          ? null
                                          : () => onOpenQuote!(job.quoteId!),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPaper,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusPaper,
                                          ),
                                          border: Border.all(
                                            color: AppColors.hairline,
                                          ),
                                        ),
                                        child: Text(
                                          job.quoteNumber!,
                                          style: AppTextStyles.monoRef.copyWith(
                                            color: AppColors.accentPressed,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              // Expandable site notes & interactive checklist
                              AnimatedSize(
                                duration: disableAnim
                                    ? Duration.zero
                                    : AppSpacing.tabDuration,
                                curve: AppSpacing.motionCurve,
                                alignment: Alignment.topCenter,
                                child: isExpanded
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            height: AppSpacing.s12,
                                          ),
                                          const Divider(
                                            color: AppColors.hairline,
                                          ),
                                          const SizedBox(
                                            height: AppSpacing.s12,
                                          ),
                                          Text(
                                            'Site notes',
                                            style: AppTextStyles.metaMedium
                                                .copyWith(
                                                  color: AppColors.textMuted,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            job.siteNotes.isEmpty
                                                ? 'No special access notes recorded.'
                                                : job.siteNotes,
                                            style: AppTextStyles.caption,
                                          ),
                                          const SizedBox(
                                            height: AppSpacing.s12,
                                          ),
                                          Text(
                                            'Checklist',
                                            style: AppTextStyles.metaMedium
                                                .copyWith(
                                                  color: AppColors.textMuted,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          ...job.checklist.map(
                                            (item) => JobChecklistTile(
                                              item: item,
                                              onToggle: () =>
                                                  onToggleChecklist(item.id),
                                            ),
                                          ),
                                        ],
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              const SizedBox(height: AppSpacing.s8),
                              Row(
                                children: [
                                  if (nextStatus != null && actionLabel != null)
                                    Expanded(
                                      child: nextStatus == JobStatus.inProgress
                                          ? FieldButton.primary(
                                              label: actionLabel,
                                              compact: true,
                                              isLoading: isUpdating,
                                              icon: Icons.play_arrow_rounded,
                                              onPressed: () =>
                                                  onProgressStatus(nextStatus),
                                            )
                                          : FieldButton.secondary(
                                              label: actionLabel,
                                              compact: true,
                                              isLoading: isUpdating,
                                              icon: Icons
                                                  .check_circle_outline_rounded,
                                              onPressed: () =>
                                                  onProgressStatus(nextStatus),
                                            ),
                                    )
                                  else
                                    const Spacer(),
                                  const SizedBox(width: AppSpacing.s4),
                                  Semantics(
                                    button: true,
                                    label: isExpanded
                                        ? 'Hide job details'
                                        : 'Open job details',
                                    child: TextButton.icon(
                                      onPressed: onToggleExpand,
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(
                                          AppSpacing.minTouchTarget,
                                          AppSpacing.minTouchTarget,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s8,
                                        ),
                                        foregroundColor: isActive
                                            ? AppColors.accentPressed
                                            : AppColors.textSecondary,
                                        textStyle: AppTextStyles.metaMedium,
                                      ),
                                      icon: Icon(
                                        isExpanded
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        isExpanded ? 'Hide job' : 'Open job',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
