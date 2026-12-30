import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/catalog/presentation/screens/catalog_screen.dart';
import '../../features/catalog/presentation/widgets/business_profile_form.dart';
import '../../features/clients/presentation/screens/clients_screen.dart';
import '../../features/quotes/presentation/bloc/quotes_actions.dart';
import '../../features/quotes/presentation/bloc/quotes_bloc.dart';
import '../../features/quotes/presentation/screens/quote_builder_screen.dart';
import '../../features/quotes/presentation/screens/quotes_screen.dart';
import '../../features/schedule/presentation/screens/schedule_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Root 4-tab application shell preserving scroll/filter state via IndexedStack.
class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openQuotePreview(String quoteId) {
    _selectTab(1);
    context.read<QuotesBloc>().add(OpenQuotePdfPreviewAction(quoteId));
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.ground,
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: [
              ScheduleScreen(
                clock: widget.clock,
                onNewQuote: () => QuoteBuilderScreen.show(context),
                onOpenQuotesTab: () => _selectTab(1),
                onOpenQuotePreview: _openQuotePreview,
                onOpenBusinessProfile: () => BusinessProfileSheet.show(context),
              ),
              const QuotesScreen(),
              ClientsScreen(
                onNewQuoteForClient: (clientId) => QuoteBuilderScreen.show(
                  context,
                  preselectedClientId: clientId,
                ),
                onOpenQuotePreview: _openQuotePreview,
              ),
              CatalogScreen(
                onUseItemInQuote: (item) => QuoteBuilderScreen.show(
                  context,
                  initialCatalogItem: item,
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _FieldBottomNav(
              selectedIndex: _selectedIndex,
              safeBottom: safeBottom,
              onSelect: _selectTab,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldBottomNav extends StatelessWidget {
  const _FieldBottomNav({
    required this.selectedIndex,
    required this.safeBottom,
    required this.onSelect,
  });

  final int selectedIndex;
  final double safeBottom;
  final ValueChanged<int> onSelect;

  static const List<({String label, IconData icon, String semantic})> _tabs = [
    (
      label: 'Today',
      icon: Icons.calendar_today_rounded,
      semantic: 'Today tab',
    ),
    (
      label: 'Quotes',
      icon: Icons.description_rounded,
      semantic: 'Quotes tab',
    ),
    (
      label: 'Clients',
      icon: Icons.business_rounded,
      semantic: 'Clients tab',
    ),
    (
      label: 'Pricebook',
      icon: Icons.inventory_2_rounded,
      semantic: 'Pricebook tab',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.only(bottom: safeBottom),
      child: SizedBox(
        height: AppSpacing.bottomNavHeight,
        child: Row(
          children: List<Widget>.generate(_tabs.length, (index) {
            final tab = _tabs[index];
            final active = selectedIndex == index;
            return Expanded(
              child: Semantics(
                selected: active,
                button: true,
                label: tab.semantic,
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: AppSpacing.tabDuration,
                        curve: AppSpacing.motionCurve,
                        width: 32,
                        height: 2,
                        color: active ? AppColors.accent : Colors.transparent,
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tab.icon,
                              size: 20,
                              color: active
                                  ? AppColors.accent
                                  : AppColors.iconMuted,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tab.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.meta.copyWith(
                                fontWeight: active
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                                color: active
                                    ? AppColors.accent
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
