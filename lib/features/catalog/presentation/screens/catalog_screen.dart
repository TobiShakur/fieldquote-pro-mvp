import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../quotes/domain/entities/quote_line_item_category.dart';
import '../../domain/entities/catalog_item_entity.dart';
import '../bloc/catalog_actions.dart';
import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_state.dart';
import '../widgets/business_profile_form.dart';
import '../widgets/catalog_item_card.dart';
import '../widgets/catalog_item_form_sheet.dart';

/// Tab 4 — Segmented Pricebook Catalog and Business Profile settings.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.onUseItemInQuote,
  });

  final ValueChanged<CatalogItemEntity> onUseItemInQuote;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<CatalogBloc, CatalogState>(
          listenWhen: (prev, curr) =>
              prev.error != curr.error && curr.error != null,
          listener: (context, state) async {
            if (ModalRoute.of(context)?.isCurrent != true) return;
            final error = state.error;
            if (error == null) return;
            await showFieldQuoteErrorDialog(context, error);
            if (context.mounted) {
              context.read<CatalogBloc>().add(const ClearCatalogErrorAction());
            }
          },
        ),
        BlocListener<CatalogBloc, CatalogState>(
          listenWhen: (prev, curr) =>
              prev.feedbackMessage != curr.feedbackMessage &&
              curr.feedbackMessage != null,
          listener: (context, state) {
            final msg = state.feedbackMessage;
            if (msg == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
            context.read<CatalogBloc>().add(const ClearCatalogToastAction());
          },
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<CatalogBloc, CatalogState>(
          buildWhen: (prev, curr) =>
              prev.activeTab != curr.activeTab ||
              prev.items != curr.items ||
              prev.activeCategory != curr.activeCategory ||
              prev.searchQuery != curr.searchQuery ||
              prev.profile != curr.profile ||
              prev.isLoading != curr.isLoading ||
              prev.isSavingProfile != curr.isSavingProfile,
          builder: (context, state) {
            final targetMargin = state.profile?.targetMarginPercent ?? 35.0;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s12,
                    AppSpacing.s16,
                    AppSpacing.s12,
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Pricebook', style: AppTextStyles.pageTitle),
                      ),
                      if (state.activeTab == CatalogTab.pricebook)
                        FieldButton.primary(
                          label: 'Add item',
                          icon: Icons.add_rounded,
                          compact: true,
                          semanticLabel: 'Add pricebook item',
                          onPressed: () => CatalogItemFormSheet.show(
                            context,
                            targetMarginPercent: targetMargin,
                          ),
                        ),
                    ],
                  ),
                ),

                // Segmented switcher (Pricebook | Business profile)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.inset,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                    ),
                    child: Row(
                      children: [
                        _SegmentButton(
                          label: 'Pricebook',
                          selected: state.activeTab == CatalogTab.pricebook,
                          onTap: () => context.read<CatalogBloc>().add(
                            const SelectCatalogTabAction(CatalogTab.pricebook),
                          ),
                        ),
                        _SegmentButton(
                          label: 'Business profile',
                          selected: state.activeTab == CatalogTab.profile,
                          onTap: () => context.read<CatalogBloc>().add(
                            const SelectCatalogTabAction(CatalogTab.profile),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),

                if (state.activeTab == CatalogTab.profile)
                  Expanded(
                    child: state.profile == null
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.s16,
                              0,
                              AppSpacing.s16,
                              AppSpacing.bottomNavHeight +
                                  safeBottom +
                                  AppSpacing.s24,
                            ),
                            child: BusinessProfileForm(
                              profile: state.profile!,
                              isSaving: state.isSavingProfile,
                            ),
                          ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    child: Semantics(
                      textField: true,
                      label: 'Search pricebook by SKU or service',
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (value) => context
                            .read<CatalogBloc>()
                            .add(UpdateCatalogSearchAction(value)),
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: 'Search SKU or service',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.iconMuted,
                          ),
                          suffixIcon: state.searchQuery.isEmpty
                              ? null
                              : Semantics(
                                  button: true,
                                  label: 'Clear search',
                                  child: IconButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      context.read<CatalogBloc>().add(
                                        const UpdateCatalogSearchAction(''),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  SizedBox(
                    height: AppSpacing.minTouchTarget,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: QuoteLineItemCategory.values.length + 1,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.s8),
                      itemBuilder: (context, index) {
                        final category = index == 0
                            ? null
                            : QuoteLineItemCategory.values[index - 1];
                        final selected = state.activeCategory == category;
                        final label = category == null ? 'All' : category.label;
                        return Semantics(
                          selected: selected,
                          button: true,
                          label: 'Filter pricebook: $label',
                          child: InkWell(
                            onTap: () => context.read<CatalogBloc>().add(
                              SelectCatalogCategoryAction(category),
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusControl,
                            ),
                            child: SizedBox(
                              height: AppSpacing.minTouchTarget,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: AppSpacing.filterDuration,
                                  curve: AppSpacing.motionCurve,
                                  constraints: const BoxConstraints(minHeight: 36),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.textPrimary
                                        : AppColors.inset,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusControl,
                                    ),
                                  ),
                                  child: Text(
                                    label,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: selected
                                          ? AppColors.surface
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  const Divider(color: AppColors.hairline),
                  Expanded(
                    child: state.filteredItems.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            children: [
                              EmptyStateView(
                                icon: Icons.inventory_2_rounded,
                                title: state.items.isEmpty
                                    ? 'No pricebook items yet'
                                    : 'No items match your filter',
                                message: state.items.isEmpty
                                    ? 'Add standard labor, materials, and equipment rates.'
                                    : 'Clear search or switch category.',
                                actionLabel: state.items.isEmpty
                                    ? 'Add item'
                                    : 'Clear filters',
                                onAction: () {
                                  if (state.items.isEmpty) {
                                    CatalogItemFormSheet.show(
                                      context,
                                      targetMarginPercent: targetMargin,
                                    );
                                  } else {
                                    _searchCtrl.clear();
                                    context.read<CatalogBloc>().add(
                                      const UpdateCatalogSearchAction(''),
                                    );
                                    context.read<CatalogBloc>().add(
                                      const SelectCatalogCategoryAction(null),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : ListView(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.s16,
                              AppSpacing.s12,
                              AppSpacing.s16,
                              AppSpacing.bottomNavHeight +
                                  safeBottom +
                                  AppSpacing.s24,
                            ),
                            children: [
                              ArchitecturalCard(
                                padding: EdgeInsets.zero,
                                child: Column(
                                  children: List<Widget>.generate(
                                    state.filteredItems.length,
                                    (index) {
                                      final item = state.filteredItems[index];
                                      return Column(
                                        children: [
                                          CatalogItemCard(
                                            item: item,
                                            targetMarginPercent: targetMargin,
                                            onEdit: () =>
                                                CatalogItemFormSheet.show(
                                              context,
                                              editingItem: item,
                                              targetMarginPercent: targetMargin,
                                            ),
                                            onDelete: () => context
                                                .read<CatalogBloc>()
                                                .add(
                                                  DeleteCatalogItemAction(
                                                    item.id,
                                                  ),
                                                ),
                                            onUseInQuote: () =>
                                                widget.onUseItemInQuote(item),
                                          ),
                                          if (index <
                                              state.filteredItems.length - 1)
                                            const Divider(
                                              color: AppColors.hairline,
                                              height: 1,
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          child: AnimatedContainer(
            duration: AppSpacing.filterDuration,
            curve: AppSpacing.motionCurve,
            constraints: const BoxConstraints(minHeight: 36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                color:
                    selected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
