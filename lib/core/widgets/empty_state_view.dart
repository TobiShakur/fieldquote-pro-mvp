import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'architectural_card.dart';
import 'field_button.dart';

/// Quiet typographic empty state with flat stone icon square and clear CTA.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return ArchitecturalCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSpacing.s48,
            height: AppSpacing.s48,
            decoration: BoxDecoration(
              color: AppColors.inset,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 24, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            title,
            style: AppTextStyles.sectionHeading,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            message,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.s20),
            FieldButton.primary(
              label: actionLabel!,
              onPressed: onAction,
              compact: true,
            ),
          ],
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: AppSpacing.s8),
            FieldButton.secondary(
              label: secondaryLabel!,
              onPressed: onSecondary,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}
