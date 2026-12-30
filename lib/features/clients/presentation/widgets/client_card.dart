import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/client_summary_entity.dart';

/// Directory row rendering warm monogram, full-width client name, quiet muted
/// segment metadata, wrapped address, and explicitly labeled Approved total.
class ClientCard extends StatelessWidget {
  const ClientCard({
    super.key,
    required this.summary,
    required this.colorIndex,
    required this.onTap,
  });

  final ClientSummaryEntity summary;
  final int colorIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final client = summary.client;
    final tint =
        AppColors.monogramTints[colorIndex % AppColors.monogramTints.length];
    final billed = CurrencyFormatter.formatUsd(summary.lifetimeBilled);
    final quoteWord = summary.linkedQuotesCount == 1 ? 'quote' : 'quotes';
    final jobWord = summary.linkedJobsCount == 1 ? 'job' : 'jobs';

    final hasDistinctContact = client.contactName.trim().isNotEmpty &&
        client.contactName.trim().toLowerCase() !=
            client.name.trim().toLowerCase();
    final primaryContactValue =
        client.phone.trim().isNotEmpty ? client.phone : client.email;

    return Semantics(
      button: true,
      label:
          '${client.name}, ${client.segment.label}, $billed approved, ${summary.linkedQuotesCount} $quoteWord, ${summary.linkedJobsCount} $jobWord',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  client.initials,
                  style: AppTextStyles.metaMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full-width name — segment moved quietly to metadata row below
                    Text(
                      client.name,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (hasDistinctContact) ...[
                      Text(
                        '${client.segment.label} · ${client.contactName}',
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (primaryContactValue.trim().isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          primaryContactValue,
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.textMuted,
                            fontFeatures: AppTextStyles.tabular,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ] else
                      Text(
                        '${client.segment.label} · $primaryContactValue',
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.textMuted,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      client.propertyAddress,
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            '${summary.linkedQuotesCount} $quoteWord · ${summary.linkedJobsCount} $jobWord',
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Approved',
                              style: AppTextStyles.meta.copyWith(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              billed,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontFeatures: AppTextStyles.tabular,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 2),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.iconMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
