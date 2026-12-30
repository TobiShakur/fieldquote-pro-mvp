import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Bundled Inter and JetBrains Mono typography styles.
///
/// Strictly avoids bold (`w700+`) weights and ALL-CAPS tracked labels.
abstract final class AppTextStyles {
  static const String uiFont = 'Inter';
  static const String monoFont = 'JetBrainsMono';
  static const List<FontFeature> tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle displayKpiLead = TextStyle(
    fontFamily: uiFont,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.56,
    color: AppColors.textPrimary,
    fontFeatures: tabular,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: uiFont,
    fontSize: 24,
    height: 28 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.48,
    color: AppColors.textPrimary,
  );

  static const TextStyle kpiValue = TextStyle(
    fontFamily: uiFont,
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
    fontFeatures: tabular,
  );

  static const TextStyle sheetTitle = TextStyle(
    fontFamily: uiFont,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.18,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: uiFont,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.surface,
  );

  static const TextStyle fieldLabel = TextStyle(
    fontFamily: uiFont,
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: uiFont,
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: tabular,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: uiFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.12,
    color: AppColors.textMuted,
    fontFeatures: tabular,
  );

  static const TextStyle metaMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontFeatures: tabular,
  );

  static const TextStyle monoId = TextStyle(
    fontFamily: monoFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontFeatures: tabular,
  );

  static const TextStyle monoRef = TextStyle(
    fontFamily: monoFont,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.11,
    color: AppColors.textMuted,
    fontFeatures: tabular,
  );

  static const TextStyle pdfDocTitle = TextStyle(
    fontFamily: uiFont,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.44,
    color: AppColors.textPrimary,
  );

  static const TextStyle pdfBody = TextStyle(
    fontFamily: uiFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    fontFeatures: tabular,
  );

  static const TextStyle stageTitle = TextStyle(
    fontFamily: uiFont,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.56,
    color: AppColors.stageInk,
  );

  static const TextStyle stageBody = TextStyle(
    fontFamily: uiFont,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: FontWeight.w400,
    color: AppColors.stageSecondary,
  );

  static const TextTheme textTheme = TextTheme(
    displaySmall: displayKpiLead,
    headlineSmall: pageTitle,
    titleLarge: sheetTitle,
    titleMedium: sectionHeading,
    bodyLarge: bodyMedium,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: buttonLabel,
    labelMedium: metaMedium,
    labelSmall: meta,
  );
}
