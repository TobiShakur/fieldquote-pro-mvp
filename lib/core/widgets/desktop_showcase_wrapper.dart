import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/external_link_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Responsive desktop showcase wrapper (`width >= 900px`).
///
/// Below `900px`, renders [child] full-bleed for mobile viewports. At or above
/// `900px`, frames the mobile application inside a `390x844` matte slate phone
/// bezel beside a warm daylight stone presentation sidebar.
class DesktopShowcaseWrapper extends StatefulWidget {
  const DesktopShowcaseWrapper({
    super.key,
    required this.child,
  });

  final Widget child;

  static const double _phoneWidth = 390;
  static const double _phoneHeight = 844;
  static const double _bezelPadding = 12;
  static const double _bezelWidth = _phoneWidth + (_bezelPadding * 2);
  static const double _bezelHeight = _phoneHeight + (_bezelPadding * 2);

  static const String _githubUrl =
      'https://github.com/TobiShakur/fieldquote-pro-mvp';
  static const String _linkedInUrl =
      'https://www.linkedin.com/in/tobias-gutierrez-reboredo-991084279/';
  static const String _emailUrl = 'mailto:tobigutierrez26@gmail.com';
  static const String _emailAddress = 'tobigutierrez26@gmail.com';

  @override
  State<DesktopShowcaseWrapper> createState() => _DesktopShowcaseWrapperState();
}

class _DesktopShowcaseWrapperState extends State<DesktopShowcaseWrapper> {
  String? _copyConfirmation;
  int _confirmationToken = 0;

  Future<void> _handleLinkTap(String label, String url, String fallbackCopy) async {
    final opened = openExternalLink(url);
    if (!opened && mounted) {
      await Clipboard.setData(ClipboardData(text: fallbackCopy));
      if (!mounted) return;
      final token = ++_confirmationToken;
      final message = '$label copied to clipboard';
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
      setState(() => _copyConfirmation = message);
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (mounted && _confirmationToken == token) {
          setState(() => _copyConfirmation = null);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      textStyle: const TextStyle(decoration: TextDecoration.none),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < AppSpacing.desktopBreakpoint) {
            return widget.child;
          }

          final isCompactDesktop = constraints.maxWidth < 1040;
          final sidebarWidth = isCompactDesktop ? 390.0 : 400.0;
          final gap = isCompactDesktop ? 32.0 : 56.0;
          final outerHorizontal = isCompactDesktop ? 24.0 : 40.0;
          final availablePhoneHeight =
              (constraints.maxHeight - 48).clamp(320.0, DesktopShowcaseWrapper._bezelHeight);

          return ColoredBox(
            color: AppColors.stageBackdrop,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: outerHorizontal,
                    vertical: AppSpacing.s24,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: sidebarWidth,
                        child: SingleChildScrollView(
                          child: _ShowcaseSidebar(
                            copyConfirmation: _copyConfirmation,
                            onLinkTap: _handleLinkTap,
                          ),
                        ),
                      ),
                      SizedBox(width: gap),
                      Flexible(
                        child: SizedBox(
                          height: availablePhoneHeight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _PhoneBezelFrame(child: widget.child),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShowcaseSidebar extends StatelessWidget {
  const _ShowcaseSidebar({
    required this.onLinkTap,
    this.copyConfirmation,
  });

  final Future<void> Function(String label, String url, String fallbackCopy)
      onLinkTap;
  final String? copyConfirmation;

  static const List<String> _stackTags = <String>[
    'Flutter',
    'Dart 3',
    'BLoC',
    'Clean architecture',
    'Offline-first',
    'Pure-Dart PDF',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.architecture_rounded,
                size: 20,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            const Text('FieldQuote', style: AppTextStyles.stageTitle),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        const Text(
          'CRM, field schedule, and instant PDF estimates for commercial trade contractors. Built for fast on-site quoting with live margin checks.',
          style: AppTextStyles.stageBody,
        ),
        const SizedBox(height: AppSpacing.s24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.stageSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCardLarge),
            border: Border.all(color: AppColors.stageBorder),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Try in 10s',
                style: TextStyle(
                  fontFamily: AppTextStyles.uiFont,
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.stageInk,
                ),
              ),
              SizedBox(height: AppSpacing.s12),
              _HintRow(
                icon: Icons.calendar_today_rounded,
                text: 'Inspect today\u2019s field visits and job checklists',
              ),
              SizedBox(height: AppSpacing.s8),
              _HintRow(
                icon: Icons.add_rounded,
                text: 'Tap New quote to test live gross margin math',
              ),
              SizedBox(height: AppSpacing.s8),
              _HintRow(
                icon: Icons.visibility_outlined,
                text: 'Open any quote to preview and export the PDF',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        Text(
          'Stack',
          style: AppTextStyles.metaMedium.copyWith(color: AppColors.stageMuted),
        ),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: _stackTags
              .map(
                (tag) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.stageTagBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusTag),
                    border: Border.all(color: AppColors.stageBorder),
                  ),
                  child: Text(
                    tag,
                    style: AppTextStyles.metaMedium.copyWith(
                      color: AppColors.stageTagInk,
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.s24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.stageSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCardLarge),
            border: Border.all(color: AppColors.stageBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tobías Gutiérrez',
                style: TextStyle(
                  fontFamily: AppTextStyles.uiFont,
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.stageInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Mobile Software Engineer',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.stageSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s16,
                children: [
                  _ShowcaseLink(
                    label: 'GitHub',
                    semanticLabel: 'Open Tobías Gutiérrez GitHub profile',
                    onTap: () => onLinkTap(
                      'GitHub link',
                      DesktopShowcaseWrapper._githubUrl,
                      DesktopShowcaseWrapper._githubUrl,
                    ),
                  ),
                  _ShowcaseLink(
                    label: 'LinkedIn',
                    semanticLabel: 'Open LinkedIn profile',
                    onTap: () => onLinkTap(
                      'LinkedIn link',
                      DesktopShowcaseWrapper._linkedInUrl,
                      DesktopShowcaseWrapper._linkedInUrl,
                    ),
                  ),
                  _ShowcaseLink(
                    label: 'Email',
                    semanticLabel: 'Send email to Tobías Gutiérrez',
                    onTap: () => onLinkTap(
                      'Email address',
                      DesktopShowcaseWrapper._emailUrl,
                      DesktopShowcaseWrapper._emailAddress,
                    ),
                  ),
                ],
              ),
              if (copyConfirmation != null) ...[
                const SizedBox(height: AppSpacing.s4),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    copyConfirmation!,
                    style: AppTextStyles.meta.copyWith(
                      color: AppColors.accentPressed,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          'Runs locally in your browser with sample trade data',
          style: AppTextStyles.meta.copyWith(color: AppColors.stageMuted),
        ),
      ],
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: AppColors.stageLink),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.stageSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShowcaseLink extends StatefulWidget {
  const _ShowcaseLink({
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<_ShowcaseLink> createState() => _ShowcaseLinkState();
}

class _ShowcaseLinkState extends State<_ShowcaseLink> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
              minWidth: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
              border: Border.all(
                color: _focused ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: Text(
                widget.label,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  color: _hovered ? AppColors.accent : AppColors.stageLink,
                  decoration: TextDecoration.underline,
                  decorationColor: (_hovered
                          ? AppColors.accent
                          : AppColors.stageLink)
                      .withValues(alpha: _hovered ? 0.9 : 0.45),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneBezelFrame extends StatelessWidget {
  const _PhoneBezelFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const outerWidth = DesktopShowcaseWrapper._bezelWidth + 6;
    return SizedBox(
      width: outerWidth,
      height: DesktopShowcaseWrapper._bezelHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Side matte hardware buttons
          Positioned(
            left: 0,
            top: 150,
            child: Container(
              width: 3,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.deviceButton,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 196,
            child: Container(
              width: 3,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.deviceButton,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 256,
            child: Container(
              width: 3,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.deviceButton,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 210,
            child: Container(
              width: 3,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.deviceButton,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Main bezel body
          Container(
            width: DesktopShowcaseWrapper._bezelWidth,
            height: DesktopShowcaseWrapper._bezelHeight,
            padding: const EdgeInsets.all(DesktopShowcaseWrapper._bezelPadding),
            decoration: BoxDecoration(
              color: AppColors.deviceBezel,
              borderRadius: BorderRadius.circular(AppSpacing.radiusBezel),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.16),
                  blurRadius: 64,
                  offset: const Offset(0, 24),
                ),
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusScreen),
              child: ColoredBox(
                color: AppColors.ground,
                child: SizedBox(
                  width: DesktopShowcaseWrapper._phoneWidth,
                  height: DesktopShowcaseWrapper._phoneHeight,
                  child: Stack(
                    children: [
                      MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: const Size(
                            DesktopShowcaseWrapper._phoneWidth,
                            DesktopShowcaseWrapper._phoneHeight,
                          ),
                          padding: const EdgeInsets.only(top: 44, bottom: 20),
                          viewPadding:
                              const EdgeInsets.only(top: 44, bottom: 20),
                        ),
                        child: child,
                      ),

                      // Simulated status bar overlaid strictly inside 44px inset
                      IgnorePointer(
                        child: SizedBox(
                          height: 44,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '9:41',
                                    style: AppTextStyles.metaMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 108,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: AppColors.deviceIsland,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.signal_cellular_alt_rounded,
                                        size: 14,
                                        color: AppColors.textPrimary,
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.wifi_rounded,
                                        size: 14,
                                        color: AppColors.textPrimary,
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.battery_full_rounded,
                                        size: 14,
                                        color: AppColors.textPrimary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Simulated bottom home indicator inside 20px inset
                      IgnorePointer(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              width: 128,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.textPrimary.withValues(
                                  alpha: 0.30,
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
