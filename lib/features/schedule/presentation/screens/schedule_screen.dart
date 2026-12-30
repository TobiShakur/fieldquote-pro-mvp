import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/job_entity.dart';
import '../bloc/schedule_actions.dart';
import '../bloc/schedule_bloc.dart';
import '../bloc/schedule_state.dart';
import '../widgets/job_timeline_card.dart';
import '../widgets/kpi_strip_widget.dart';

/// Tab 1 — Today KPIs and chronological field dispatch timeline.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({
    super.key,
    required this.onNewQuote,
    required this.onOpenQuotesTab,
    required this.onOpenQuotePreview,
    required this.onOpenBusinessProfile,
    this.clock,
  });

  final VoidCallback onNewQuote;
  final VoidCallback onOpenQuotesTab;
  final ValueChanged<String> onOpenQuotePreview;
  final VoidCallback onOpenBusinessProfile;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final now = (clock ?? DateTime.now)();
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return BlocConsumer<ScheduleBloc, ScheduleState>(
      listenWhen: (prev, curr) => prev.error != curr.error && curr.error != null,
      listener: (context, state) async {
        final error = state.error;
        if (error == null) return;
        await showFieldQuoteErrorDialog(context, error);
        if (context.mounted) {
          context.read<ScheduleBloc>().add(const ClearScheduleErrorAction());
        }
      },
      buildWhen: (prev, curr) =>
          prev.jobs != curr.jobs ||
          prev.kpis != curr.kpis ||
          prev.isLoading != curr.isLoading ||
          prev.expandedJobIds != curr.expandedJobIds ||
          prev.updatingJobId != curr.updatingJobId,
      builder: (context, state) {
        final todayActive = state.todayJobs(now);
        final upcoming = state.upcomingJobs(now);
        final completed = state.completedJobs();

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.accent,
            onRefresh: () async {
              final bloc = context.read<ScheduleBloc>();
              final next = bloc.stream.first.timeout(
                const Duration(milliseconds: 350),
                onTimeout: () => bloc.state,
              );
              bloc.add(const LoadScheduleAction(isRefresh: true));
              await next;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s12,
                    AppSpacing.s16,
                    AppSpacing.s16,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormatter.formatHeaderDate(now),
                                style: AppTextStyles.pageTitle.copyWith(
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Field schedule and daily snapshot',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: 'Open business profile settings',
                          child: IconButton(
                            onPressed: onOpenBusinessProfile,
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.minTouchTarget,
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            icon: const Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        FieldButton.primary(
                          label: 'New',
                          icon: Icons.add_rounded,
                          compact: true,
                          semanticLabel: 'New quote',
                          onPressed: onNewQuote,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  sliver: SliverToBoxAdapter(
                    child: KpiStripWidget(
                      kpis: state.kpis,
                      isLoading: state.isLoading,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s24),
                ),

                // Today section
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  sliver: SliverToBoxAdapter(
                    child: SectionHeader(
                      title: 'Today',
                      countLabel: '${todayActive.length} active',
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s12),
                ),
                if (state.isLoading && state.jobs.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    sliver: SliverToBoxAdapter(child: _ScheduleLoadingShell()),
                  )
                else if (todayActive.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: EmptyStateView(
                        icon: Icons.calendar_today_rounded,
                        title: 'No open visits left today',
                        message:
                            'Open Quotes to schedule an approved proposal onto the timeline.',
                        actionLabel: 'View quotes',
                        onAction: onOpenQuotesTab,
                      ),
                    ),
                  )
                else
                  _buildJobSliverList(context, todayActive, state, now),

                // Upcoming section
                if (upcoming.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.s12),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: 'Upcoming',
                        countLabel: '${upcoming.length} scheduled',
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.s12),
                  ),
                  _buildJobSliverList(context, upcoming, state, now),
                ],

                // Completed section
                if (completed.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.s12),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: 'Completed',
                        countLabel: '${completed.length} done',
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.s12),
                  ),
                  _buildJobSliverList(context, completed, state, now),
                ],

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppSpacing.bottomNavHeight + safeBottom + AppSpacing.s24,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  SliverPadding _buildJobSliverList(
    BuildContext context,
    List<JobEntity> jobs,
    ScheduleState state,
    DateTime now,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      sliver: SliverList.builder(
        itemCount: jobs.length,
        itemBuilder: (context, index) {
          final job = jobs[index];
          return JobTimelineCard(
            job: job,
            referenceNow: now,
            isExpanded: state.expandedJobIds.contains(job.id),
            isUpdating: state.updatingJobId == job.id,
            showTopRail: index > 0,
            showBottomRail: index < jobs.length - 1,
            onToggleExpand: () => context
                .read<ScheduleBloc>()
                .add(ToggleJobExpandedAction(job.id)),
            onProgressStatus: (next) => context.read<ScheduleBloc>().add(
              ProgressJobStatusAction(jobId: job.id, nextStatus: next),
            ),
            onToggleChecklist: (itemId) => context.read<ScheduleBloc>().add(
              ToggleChecklistItemAction(jobId: job.id, itemId: itemId),
            ),
            onOpenQuote: onOpenQuotePreview,
          );
        },
      ),
    );
  }
}

class _ScheduleLoadingShell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Loading field schedule',
      child: Column(
        children: List<Widget>.generate(
          2,
          (index) => Container(
            height: 112,
            margin: const EdgeInsets.only(bottom: AppSpacing.s12),
            decoration: BoxDecoration(
              color: AppColors.inset,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCardLarge),
            ),
          ),
        ),
      ),
    );
  }
}
