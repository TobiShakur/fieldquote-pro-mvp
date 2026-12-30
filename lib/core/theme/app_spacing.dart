import 'package:material_ui/material_ui.dart';

/// Strict 4px spacing, radii, and motion constants for FieldQuote.
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s44 = 44;
  static const double s48 = 48;
  static const double s56 = 56;
  static const double s64 = 64;

  static const double bottomNavHeight = 64;
  static const double minTouchTarget = 44;
  static const double desktopBreakpoint = 900;

  static const double radiusPaper = 4;
  static const double radiusTag = 6;
  static const double radiusControl = 8;
  static const double radiusCard = 12;
  static const double radiusCardLarge = 16;
  static const double radiusSheet = 20;
  static const double radiusScreen = 32;
  static const double radiusBezel = 44;

  /// Single calm architectural easing curve (zero overshoot or bounce).
  static const Curve motionCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration fastDuration = Duration(milliseconds: 140);
  static const Duration filterDuration = Duration(milliseconds: 160);
  static const Duration tabDuration = Duration(milliseconds: 180);
  static const Duration barDuration = Duration(milliseconds: 240);
  static const Duration sheetEnterDuration = Duration(milliseconds: 300);
}
