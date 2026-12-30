import 'package:material_ui/material_ui.dart';

/// Daylight Architectural Paper color tokens for FieldQuote.
///
/// Every text/surface pair is verified to meet WCAG 2.2 AA (`>= 4.5:1`).
/// Use [iconMuted] / [borderMuted] (`#7D8494`) strictly for non-text UI
/// (`>= 3.0:1`), and [textMuted] (`#636A78`) for readable muted text.
abstract final class AppColors {
  // Warm stone neutral surfaces
  static const Color ground = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color paperBand = Color(0xFFF2F0EA);
  static const Color inset = Color(0xFFEFECE6);
  static const Color hoverWash = Color(0xFFE5E1D9);
  static const Color hairline = Color(0xFFE2DFD7);
  static const Color marginTrack = Color(0xFFD9D5CC);
  static const Color borderControl = Color(0xFF858B99);
  static const Color borderMuted = Color(0xFF7D8494);
  static const Color dragHandle = Color(0xFFD5D1C7);

  // Neutral inks
  static const Color textPrimary = Color(0xFF16181D);
  static const Color textSecondary = Color(0xFF525866);
  static const Color textMuted = Color(0xFF636A78);
  static const Color iconMuted = Color(0xFF7D8494);

  // Workshop Teal accent (white text contrast = 5.47:1)
  static const Color accent = Color(0xFF0F766E);
  static const Color accentHover = Color(0xFF0D6760);
  static const Color accentPressed = Color(0xFF0B5D57);
  static const Color accentTint = Color(0xFFE6F2F1);
  static const Color accentTintSoft = Color(0xFFEBF4F3);

  // Semantic status pairs (deepened chip inks for >= 6.3:1 on soft fills)
  static const Color statusPending = Color(0xFFB45309);
  static const Color statusPendingInk = Color(0xFF92400E);
  static const Color statusPendingBg = Color(0xFFFBF0E1);

  static const Color statusApproved = Color(0xFF15803D);
  static const Color statusApprovedInk = Color(0xFF166534);
  static const Color statusApprovedBg = Color(0xFFEAF4EE);

  static const Color statusDeclined = Color(0xFFB91C1C);
  static const Color statusDeclinedInk = Color(0xFF991B1B);
  static const Color statusDeclinedBg = Color(0xFFFBECEC);

  static const Color statusDraftInk = Color(0xFF474D5B);
  static const Color statusDraftBg = Color(0xFFEFECE6);

  // Overlays & subtle light shadows
  static const Color scrim = Color(0x6616181D);
  static const Color shadowCard = Color(0x0D16181D);
  static const Color shadowPaper = Color(0x1416181D);

  // Desktop Showcase stage (warm daylight stone)
  static const Color stageBackdrop = Color(0xFFEAE7E0);
  static const Color stageSurface = Color(0xFFF5F3EE);
  static const Color stageBorder = Color(0xFFD2CEC4);
  static const Color stageTagBg = Color(0xFFE3E0D8);
  static const Color stageTagInk = Color(0xFF3E4451);
  static const Color stageInk = Color(0xFF16181D);
  static const Color stageSecondary = Color(0xFF4B515E);
  static const Color stageMuted = Color(0xFF59606F);
  static const Color stageLink = Color(0xFF0B5D57);

  // Matte anodized phone bezel
  static const Color deviceBezel = Color(0xFF1E2128);
  static const Color deviceButton = Color(0xFF2D313B);
  static const Color deviceIsland = Color(0xFF111317);

  // Desaturated monogram tints (stable per client index, >= 10:1 ink contrast)
  static const List<Color> monogramTints = <Color>[
    Color(0xFFE6ECEF),
    Color(0xFFEAE8E1),
    Color(0xFFE5ECE8),
    Color(0xFFECE7E3),
    Color(0xFFECE6DE),
    Color(0xFFEDEAE0),
  ];
}
