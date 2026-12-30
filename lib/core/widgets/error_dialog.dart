import 'package:material_ui/material_ui.dart';

import '../errors/fieldquote_error.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Displays a typed [FieldQuoteError] in a calm architectural AlertDialog.
Future<void> showFieldQuoteErrorDialog(
  BuildContext context,
  FieldQuoteError error,
) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: AppColors.statusDeclined,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(error.dialogTitle, style: AppTextStyles.sheetTitle),
          ),
        ],
      ),
      content: Text(error.dialogText, style: AppTextStyles.bodySecondary),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(
              AppSpacing.minTouchTarget,
              AppSpacing.minTouchTarget,
            ),
            foregroundColor: AppColors.accent,
          ),
          child: const Text('Dismiss'),
        ),
      ],
    ),
  );
}
