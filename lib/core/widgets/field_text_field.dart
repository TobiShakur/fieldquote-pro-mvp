import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Text input with an always-visible sentence-case label positioned above.
class FieldTextField extends StatelessWidget {
  const FieldTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.mono = false,
    this.tabular = false,
    this.prefixText,
    this.suffixText,
    this.readOnly = false,
    this.semanticLabel,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final bool mono;
  final bool tabular;
  final String? prefixText;
  final String? suffixText;
  final bool readOnly;
  final String? semanticLabel;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final textStyle = mono
        ? AppTextStyles.monoId.copyWith(fontSize: 14, color: AppColors.textPrimary)
        : AppTextStyles.body.copyWith(
            fontFeatures: tabular ? AppTextStyles.tabular : null,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.fieldLabel),
        const SizedBox(height: AppSpacing.s4),
        Semantics(
          textField: true,
          label: semanticLabel ?? label,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            minLines: maxLines > 1 ? 3 : 1,
            maxLength: maxLength,
            onChanged: onChanged,
            readOnly: readOnly,
            textInputAction: textInputAction,
            style: textStyle,
            decoration: InputDecoration(
              hintText: hintText,
              errorText: errorText,
              counterText: maxLength != null ? '' : null,
              errorStyle: AppTextStyles.meta.copyWith(
                color: AppColors.statusDeclined,
                fontSize: 11,
              ),
              prefixText: prefixText,
              suffixText: suffixText,
              prefixStyle: AppTextStyles.body.copyWith(
                color: AppColors.textMuted,
              ),
              suffixStyle: AppTextStyles.caption.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
