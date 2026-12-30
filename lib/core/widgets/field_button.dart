import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum FieldButtonVariant { primary, secondary, destructive }

/// Flat architectural button with inline progress ring and >= 44px hit box.
class FieldButton extends StatelessWidget {
  const FieldButton._({
    super.key,
    required this.label,
    required this.variant,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.compact = false,
    this.expand = false,
    this.semanticLabel,
  });

  const FieldButton.primary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool compact = false,
    bool expand = false,
    String? semanticLabel,
  }) : this._(
         key: key,
         label: label,
         variant: FieldButtonVariant.primary,
         onPressed: onPressed,
         icon: icon,
         isLoading: isLoading,
         compact: compact,
         expand: expand,
         semanticLabel: semanticLabel,
       );

  const FieldButton.secondary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool compact = false,
    bool expand = false,
    String? semanticLabel,
  }) : this._(
         key: key,
         label: label,
         variant: FieldButtonVariant.secondary,
         onPressed: onPressed,
         icon: icon,
         isLoading: isLoading,
         compact: compact,
         expand: expand,
         semanticLabel: semanticLabel,
       );

  const FieldButton.destructive({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool compact = false,
    bool expand = false,
    String? semanticLabel,
  }) : this._(
         key: key,
         label: label,
         variant: FieldButtonVariant.destructive,
         onPressed: onPressed,
         icon: icon,
         isLoading: isLoading,
         compact: compact,
         expand: expand,
         semanticLabel: semanticLabel,
       );

  final String label;
  final FieldButtonVariant variant;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool compact;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final height = compact ? AppSpacing.s44 : AppSpacing.s48;

    final Color background;
    final Color foreground;
    final BorderSide side;

    if (!enabled && !isLoading) {
      background = AppColors.inset;
      foreground = AppColors.textMuted;
      side = const BorderSide(color: AppColors.hairline);
    } else {
      switch (variant) {
        case FieldButtonVariant.primary:
          background = AppColors.accent;
          foreground = AppColors.surface;
          side = BorderSide.none;
        case FieldButtonVariant.secondary:
          background = AppColors.inset;
          foreground = AppColors.textPrimary;
          side = const BorderSide(color: AppColors.stageBorder);
        case FieldButtonVariant.destructive:
          background = AppColors.statusDeclined;
          foreground = AppColors.surface;
          side = BorderSide.none;
      }
    }

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: foreground,
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
        ] else if (icon != null) ...[
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.buttonLabel.copyWith(color: foreground),
          ),
        ),
      ],
    );

    final button = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: background,
          disabledBackgroundColor: background,
          foregroundColor: foreground,
          disabledForegroundColor: foreground,
          side: side,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.s12 : AppSpacing.s16,
          ),
          minimumSize: Size(AppSpacing.minTouchTarget, height),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          ),
        ),
        child: content,
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: button,
    );
  }
}
