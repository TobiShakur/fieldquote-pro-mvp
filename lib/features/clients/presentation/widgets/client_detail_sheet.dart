import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/client_summary_entity.dart';
import '../bloc/clients_actions.dart';
import '../bloc/clients_bloc.dart';
import '../bloc/clients_state.dart';
import 'client_form_sheet.dart';

/// Client Detail modal sheet showing profile details, linked quotes/jobs, and quick quote CTA.
class ClientDetailSheet extends StatelessWidget {
  const ClientDetailSheet({
    super.key,
    required this.summary,
    required this.onNewQuoteForClient,
    required this.onOpenQuotePreview,
  });

  final ClientSummaryEntity summary;
  final ValueChanged<String> onNewQuoteForClient;
  final ValueChanged<String> onOpenQuotePreview;

  static Future<void> show(
    BuildContext context, {
    required ClientSummaryEntity summary,
    required ValueChanged<String> onNewQuoteForClient,
    required ValueChanged<String> onOpenQuotePreview,
  }) {
    final bloc = context.read<ClientsBloc>()
      ..add(LoadClientHistoryAction(summary.client.id));
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      backgroundColor: AppColors.ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ClientDetailSheet(
          summary: summary,
          onNewQuoteForClient: onNewQuoteForClient,
          onOpenQuotePreview: onOpenQuotePreview,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientsBloc, ClientsState>(
      buildWhen: (prev, curr) =>
          prev.clients != curr.clients ||
          prev.selectedHistory != curr.selectedHistory,
      builder: (context, state) {
        final currentSummary = state.clients
                .where((s) => s.client.id == summary.client.id)
                .firstOrNull ??
            summary;
        final client = currentSummary.client;
        final history = state.selectedHistory?.clientId == client.id
            ? state.selectedHistory
            : null;

        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.94,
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
                      label: 'Close client details',
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        constraints: const BoxConstraints(
                          minWidth: AppSpacing.minTouchTarget,
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        client.name,
                        style: AppTextStyles.sheetTitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Edit client',
                      child: IconButton(
                        onPressed: () => ClientFormSheet.show(
                          context,
                          editingClient: client,
                        ),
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
                  ],
                ),
              ),
              const Divider(color: AppColors.hairline),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  children: [
                    ArchitecturalCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusBadge.fromClientSegment(client.segment),
                              const Spacer(),
                              Text(
                                'Lifetime billed',
                                style: AppTextStyles.meta,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Text(
                                CurrencyFormatter.formatUsd(
                                  currentSummary.lifetimeBilled,
                                ),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          if (client.contactName.trim().isNotEmpty &&
                              client.contactName.trim().toLowerCase() !=
                                  client.name.trim().toLowerCase()) ...[
                            _DetailLine(
                              icon: Icons.person_outline_rounded,
                              text: client.contactName,
                            ),
                            const SizedBox(height: AppSpacing.s8),
                          ],
                          _DetailLine(
                            icon: Icons.call_rounded,
                            text: client.phone,
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          _DetailLine(
                            icon: Icons.mail_outline_rounded,
                            text: client.email,
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          _DetailLine(
                            icon: Icons.location_on_rounded,
                            text: client.propertyAddress,
                          ),
                          if (client.notes.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.s12),
                            const Divider(color: AppColors.hairline),
                            const SizedBox(height: AppSpacing.s8),
                            Text('Account notes', style: AppTextStyles.metaMedium),
                            const SizedBox(height: 4),
                            Text(client.notes, style: AppTextStyles.caption),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    Text(
                      'Linked quotes (${history?.quotes.length ?? currentSummary.linkedQuotesCount})',
                      style: AppTextStyles.sectionHeading,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    if (history == null)
                      const SizedBox(
                        height: 64,
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      )
                    else if (history.quotes.isEmpty)
                      ArchitecturalCard(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        child: Text(
                          'No quotes created for this client yet.',
                          style: AppTextStyles.caption,
                        ),
                      )
                    else
                      ...history.quotes.map(
                        (quote) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                          child: ArchitecturalCard(
                            onTap: () {
                              Navigator.of(context).pop();
                              onOpenQuotePreview(quote.id);
                            },
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            quote.quoteNumber,
                                            style: AppTextStyles.monoId,
                                          ),
                                          const SizedBox(width: AppSpacing.s8),
                                          StatusBadge.fromQuoteStatus(
                                            quote.status,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        quote.title,
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Text(
                                  CurrencyFormatter.formatUsd(
                                    quote.totals.grandTotal,
                                  ),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontFeatures: AppTextStyles.tabular,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.s20),
                    Text(
                      'Linked jobs (${history?.jobs.length ?? currentSummary.linkedJobsCount})',
                      style: AppTextStyles.sectionHeading,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    if (history != null && history.jobs.isEmpty)
                      ArchitecturalCard(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        child: Text(
                          'No jobs scheduled for this client yet.',
                          style: AppTextStyles.caption,
                        ),
                      )
                    else if (history != null)
                      ...history.jobs.map(
                        (job) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                          child: ArchitecturalCard(
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        job.title,
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${DateFormatter.formatFullDate(job.scheduledStart)} · ${DateFormatter.formatTime24(job.scheduledStart)}',
                                        style: AppTextStyles.meta,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge.fromJobStatus(job.status),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s16),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: FieldButton.primary(
                    label: 'New quote for client',
                    icon: Icons.add_rounded,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onNewQuoteForClient(client.id);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Icon(icon, size: 16, color: AppColors.iconMuted),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
