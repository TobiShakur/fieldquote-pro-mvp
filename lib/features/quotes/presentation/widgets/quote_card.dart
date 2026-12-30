import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/margin_indicator_bar.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_status.dart';

enum _QuoteOverflowAction { copySummary, duplicate, delete }

/// Compact 3-row quote pipeline card with trailing overflow menu and zero orphan wrap row.
class QuoteCard extends StatelessWidget {
  const QuoteCard({
    super.key,
    required this.quote,
    required this.targetMarginPercent,
    required this.isProcessing,
    this.disableActions = false,
    required this.onPreviewPdf,
    required this.onCopySummary,
    required this.onDuplicateQuote,
    required this.onEditDraft,
    required this.onTransitionStatus,
    required this.onScheduleJob,
    required this.onDeleteDraft,
  });

  final QuoteEntity quote;
  final double targetMarginPercent;
  final bool isProcessing;
  final bool disableActions;
  final VoidCallback onPreviewPdf;
  final VoidCallback onCopySummary;
  final VoidCallback onDuplicateQuote;
  final VoidCallback onEditDraft;
  final ValueChanged<QuoteStatus> onTransitionStatus;
  final VoidCallback onScheduleJob;
  final VoidCallback onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    final total = CurrencyFormatter.formatUsd(quote.totals.grandTotal);
    final issued = DateFormatter.formatShortDate(quote.issuedAt);
    final margin = quote.totals.grossMarginPercent;
    final locked = isProcessing || disableActions;

    return ArchitecturalCard(
      onTap: locked ? null : onPreviewPdf,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel:
          'Quote ${quote.quoteNumber}, ${quote.clientName}, ${quote.status.label}, $total',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: ID + optional scheduled tag + status badge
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
                      quote.quoteNumber,
                      style: AppTextStyles.monoId.copyWith(
                        color: AppColors.accentPressed,
                      ),
                    ),
                    if (quote.scheduledJobId != null)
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
                          'Scheduled',
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              StatusBadge.fromQuoteStatus(quote.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            quote.clientName,
            style: AppTextStyles.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            quote.title,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s8),
          const Divider(color: AppColors.hairline, height: 1),
          const SizedBox(height: AppSpacing.s8),
          // Row 2: date, item count, margin bar, and tabular total
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '$issued · ${quote.items.length} ${quote.items.length == 1 ? 'item' : 'items'}',
                      style: AppTextStyles.meta,
                    ),
                    MarginIndicatorBar(
                      marginPercent: margin,
                      targetPercent: targetMarginPercent,
                      barWidth: 52,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                total,
                style: AppTextStyles.sectionHeading.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          // Row 3: single compact action row + trailing overflow menu
          _buildActionRow(context, locked),
        ],
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, bool locked) {
    final actions = switch (quote.status) {
      QuoteStatus.draft => <Widget>[
        FieldButton.primary(
          label: 'Send',
          compact: true,
          isLoading: isProcessing,
          icon: Icons.send_rounded,
          onPressed: locked ? null : () => onTransitionStatus(QuoteStatus.sent),
        ),
        const SizedBox(width: AppSpacing.s8),
        FieldButton.secondary(
          label: 'Edit',
          compact: true,
          icon: Icons.edit_rounded,
          onPressed: locked ? null : onEditDraft,
        ),
        const SizedBox(width: AppSpacing.s4),
        _PreviewAction(
          quoteNumber: quote.quoteNumber,
          onPressed: locked ? null : onPreviewPdf,
        ),
      ],
      QuoteStatus.sent => <Widget>[
        FieldButton.primary(
          label: 'Approve',
          compact: true,
          isLoading: isProcessing,
          icon: Icons.check_circle_outline_rounded,
          onPressed:
              locked ? null : () => onTransitionStatus(QuoteStatus.approved),
        ),
        const SizedBox(width: AppSpacing.s8),
        FieldButton.secondary(
          label: 'Decline',
          compact: true,
          onPressed:
              locked ? null : () => onTransitionStatus(QuoteStatus.declined),
        ),
        const SizedBox(width: AppSpacing.s4),
        _PreviewAction(
          quoteNumber: quote.quoteNumber,
          onPressed: locked ? null : onPreviewPdf,
        ),
      ],
      QuoteStatus.approved => <Widget>[
        if (quote.canScheduleJob) ...[
          FieldButton.primary(
            label: 'Schedule job',
            compact: true,
            isLoading: isProcessing,
            icon: Icons.calendar_today_rounded,
            onPressed: locked ? null : onScheduleJob,
          ),
          const SizedBox(width: AppSpacing.s8),
          _PreviewAction(
            quoteNumber: quote.quoteNumber,
            onPressed: locked ? null : onPreviewPdf,
          ),
        ] else
          FieldButton.secondary(
            label: 'Preview',
            compact: true,
            icon: Icons.visibility_outlined,
            onPressed: locked ? null : onPreviewPdf,
          ),
      ],
      QuoteStatus.declined => <Widget>[
        FieldButton.secondary(
          label: 'Preview',
          compact: true,
          icon: Icons.visibility_outlined,
          onPressed: locked ? null : onPreviewPdf,
        ),
      ],
    };

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: actions,
            ),
          ),
        ),
        Semantics(
          button: true,
          label: 'More actions for ${quote.quoteNumber}',
          child: PopupMenuButton<_QuoteOverflowAction>(
            enabled: !locked,
            tooltip: 'More actions',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 168,
            ),
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              side: const BorderSide(color: AppColors.hairline),
            ),
            onSelected: (action) {
              switch (action) {
                case _QuoteOverflowAction.copySummary:
                  onCopySummary();
                case _QuoteOverflowAction.duplicate:
                  onDuplicateQuote();
                case _QuoteOverflowAction.delete:
                  onDeleteDraft();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<_QuoteOverflowAction>(
                value: _QuoteOverflowAction.copySummary,
                child: Row(
                  children: [
                    Icon(
                      Icons.content_copy_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: AppSpacing.s8),
                    Text('Copy summary', style: AppTextStyles.body),
                  ],
                ),
              ),
              const PopupMenuItem<_QuoteOverflowAction>(
                value: _QuoteOverflowAction.duplicate,
                child: Row(
                  children: [
                    Icon(
                      Icons.copy_all_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: AppSpacing.s8),
                    Text('Duplicate', style: AppTextStyles.body),
                  ],
                ),
              ),
              if (quote.status == QuoteStatus.draft)
                PopupMenuItem<_QuoteOverflowAction>(
                  value: _QuoteOverflowAction.delete,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.statusDeclined,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        'Delete',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.statusDeclined,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            child: const SizedBox(
              width: AppSpacing.minTouchTarget,
              height: AppSpacing.minTouchTarget,
              child: Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewAction extends StatelessWidget {
  const _PreviewAction({
    required this.quoteNumber,
    required this.onPressed,
  });

  final String quoteNumber;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'Preview PDF for $quoteNumber',
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          foregroundColor: AppColors.textSecondary,
          disabledForegroundColor: AppColors.textMuted,
          textStyle: AppTextStyles.metaMedium,
        ),
        icon: const Icon(Icons.visibility_outlined, size: 16),
        label: const Text('Preview'),
      ),
    );
  }
}
