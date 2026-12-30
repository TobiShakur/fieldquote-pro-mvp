import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Clean sentence-case section header with optional quiet count or action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.countLabel,
    this.trailing,
  });

  final String title;
  final String? countLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.sectionHeading,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (countLabel != null) ...[
                const SizedBox(width: AppSpacing.s8),
                Text(
                  countLabel!,
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
