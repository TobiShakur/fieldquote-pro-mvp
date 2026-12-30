import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/field_text_field.dart';
import '../../../../core/widgets/margin_indicator_bar.dart';
import '../../../quotes/domain/entities/quote_line_item_category.dart';
import '../../domain/entities/catalog_item_entity.dart';
import '../bloc/catalog_actions.dart';
import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_state.dart';

/// Add / Edit modal sheet for a Pricebook SKU with live unit margin preview.
class CatalogItemFormSheet extends StatefulWidget {
  const CatalogItemFormSheet({
    super.key,
    this.editingItem,
    this.targetMarginPercent = 35.0,
  });

  final CatalogItemEntity? editingItem;
  final double targetMarginPercent;

  static Future<void> show(
    BuildContext context, {
    CatalogItemEntity? editingItem,
    double targetMarginPercent = 35.0,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<CatalogBloc>(),
        child: CatalogItemFormSheet(
          editingItem: editingItem,
          targetMarginPercent: targetMarginPercent,
        ),
      ),
    );
  }

  @override
  State<CatalogItemFormSheet> createState() => _CatalogItemFormSheetState();
}

class _CatalogItemFormSheetState extends State<CatalogItemFormSheet> {
  late final TextEditingController _skuCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late QuoteLineItemCategory _category;

  @override
  void initState() {
    super.initState();
    final item = widget.editingItem;
    _skuCtrl = TextEditingController(text: item?.sku ?? '');
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _unitCtrl = TextEditingController(text: item?.unit ?? 'ea');
    _priceCtrl = TextEditingController(
      text: item != null ? item.unitPrice.toStringAsFixed(2) : '',
    );
    _costCtrl = TextEditingController(
      text: item != null ? item.unitCost.toStringAsFixed(2) : '',
    );
    _category = item?.category ?? QuoteLineItemCategory.labor;
  }

  @override
  void dispose() {
    _skuCtrl.dispose();
    _nameCtrl.dispose();
    _unitCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  double get _previewMargin {
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0;
    return DomainBounds.computeGrossMarginPercent(sell: price, cost: cost);
  }

  void _save() {
    final price = double.tryParse(_priceCtrl.text.trim()) ?? -1;
    final cost = double.tryParse(_costCtrl.text.trim()) ?? -1;
    final item = CatalogItemEntity(
      id: widget.editingItem?.id ?? '',
      sku: _skuCtrl.text,
      name: _nameCtrl.text,
      category: _category,
      unit: _unitCtrl.text,
      unitPrice: price,
      unitCost: cost,
    );
    context.read<CatalogBloc>().add(SaveCatalogItemAction(item));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editingItem != null;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<CatalogBloc, CatalogState>(
          listenWhen: (prev, curr) =>
              prev.error != curr.error && curr.error != null,
          listener: (context, state) async {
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
              prev.lastSavedItemId != curr.lastSavedItemId &&
              curr.lastSavedItemId != null,
          listener: (context, _) {
            Navigator.of(context).pop();
          },
        ),
      ],
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dragHandle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: AppSpacing.s4,
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: isEditing ? 'Close edit item' : 'Close add item',
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.minTouchTarget,
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit pricebook item' : 'Add pricebook item',
                      style: AppTextStyles.sheetTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTouchTarget),
                ],
              ),
            ),
            const Divider(color: AppColors.hairline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Category', style: AppTextStyles.fieldLabel),
                    const SizedBox(height: AppSpacing.s4),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      decoration: BoxDecoration(
                        color: AppColors.inset,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusCard,
                        ),
                      ),
                      child: Row(
                        children: QuoteLineItemCategory.values.map((cat) {
                          final active = _category == cat;
                          return Expanded(
                            child: Semantics(
                              selected: active,
                              button: true,
                              label: cat.label,
                              child: InkWell(
                                onTap: () => setState(() => _category = cat),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusControl,
                                ),
                                child: AnimatedContainer(
                                  duration: AppSpacing.filterDuration,
                                  curve: AppSpacing.motionCurve,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.surface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusControl,
                                    ),
                                  ),
                                  child: Text(
                                    cat.label,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: active
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: active
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      children: [
                        Expanded(
                          child: FieldTextField(
                            label: 'SKU',
                            controller: _skuCtrl,
                            hintText: 'LAB-022',
                            mono: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: FieldTextField(
                            label: 'Unit',
                            controller: _unitCtrl,
                            hintText: 'hr, ea, kit',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    FieldTextField(
                      label: 'Item description',
                      controller: _nameCtrl,
                      hintText: 'After-hours emergency service',
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      children: [
                        Expanded(
                          child: FieldTextField(
                            label: 'Unit price (\$)',
                            controller: _priceCtrl,
                            hintText: '185.00',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            tabular: true,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: FieldTextField(
                            label: 'Internal cost (\$)',
                            controller: _costCtrl,
                            hintText: '72.00',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            tabular: true,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      decoration: BoxDecoration(
                        color: AppColors.paperBand,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusControl,
                        ),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Unit margin preview (internal)',
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          MarginIndicatorBar(
                            marginPercent: _previewMargin,
                            targetPercent: widget.targetMarginPercent,
                            showHealthLabel: true,
                            expandBar: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s12,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: SafeArea(
                top: false,
                child: BlocBuilder<CatalogBloc, CatalogState>(
                  buildWhen: (prev, curr) =>
                      prev.isSavingItem != curr.isSavingItem,
                  builder: (context, state) {
                    return Row(
                      children: [
                        Expanded(
                          child: FieldButton.secondary(
                            label: 'Cancel',
                            onPressed: state.isSavingItem
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: FieldButton.primary(
                            label: 'Save item',
                            isLoading: state.isSavingItem,
                            onPressed: _save,
                          ),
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
    );
  }
}
