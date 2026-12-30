import 'package:material_ui/material_ui.dart';

import '../../features/clients/domain/entities/client_segment.dart';
import '../../features/quotes/domain/entities/quote_status.dart';
import '../../features/schedule/domain/entities/job_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Semantic flat rectangular drafting tag using deepened AA-verified inks.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.dotColor,
  });

  factory StatusBadge.fromQuoteStatus(QuoteStatus status, {Key? key}) {
    return switch (status) {
      QuoteStatus.draft => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusDraftBg,
        foregroundColor: AppColors.statusDraftInk,
        dotColor: AppColors.iconMuted,
      ),
      QuoteStatus.sent => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusPendingBg,
        foregroundColor: AppColors.statusPendingInk,
        dotColor: AppColors.statusPending,
      ),
      QuoteStatus.approved => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusApprovedBg,
        foregroundColor: AppColors.statusApprovedInk,
        dotColor: AppColors.statusApproved,
      ),
      QuoteStatus.declined => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusDeclinedBg,
        foregroundColor: AppColors.statusDeclinedInk,
        dotColor: AppColors.statusDeclined,
      ),
    };
  }

  factory StatusBadge.fromJobStatus(JobStatus status, {Key? key}) {
    return switch (status) {
      JobStatus.scheduled => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusDraftBg,
        foregroundColor: AppColors.statusDraftInk,
        dotColor: AppColors.iconMuted,
      ),
      JobStatus.inProgress => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.accentTint,
        foregroundColor: AppColors.accentPressed,
        dotColor: AppColors.accent,
      ),
      JobStatus.completed => StatusBadge(
        key: key,
        label: status.label,
        backgroundColor: AppColors.statusApprovedBg,
        foregroundColor: AppColors.statusApprovedInk,
        dotColor: AppColors.statusApproved,
      ),
    };
  }

  factory StatusBadge.fromClientSegment(ClientSegment segment, {Key? key}) {
    return switch (segment) {
      ClientSegment.commercial => StatusBadge(
        key: key,
        label: segment.label,
        backgroundColor: AppColors.accentTint,
        foregroundColor: AppColors.accentPressed,
        dotColor: AppColors.accent,
      ),
      ClientSegment.residential => StatusBadge(
        key: key,
        label: segment.label,
        backgroundColor: AppColors.statusDraftBg,
        foregroundColor: AppColors.statusDraftInk,
        dotColor: AppColors.iconMuted,
      ),
    };
  }

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Status: $label',
      child: Container(
        constraints: const BoxConstraints(minHeight: 22),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.metaMedium.copyWith(color: foregroundColor),
            ),
          ],
        ),
      ),
    );
  }
}
