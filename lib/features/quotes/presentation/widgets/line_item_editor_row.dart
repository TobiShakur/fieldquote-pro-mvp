import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/quote_line_item_category.dart';
import '../../domain/entities/quote_line_item_entity.dart';

/// Editable line item row inside Quote Builder with 44dp input targets, maxLength
/// bounds, clamped quantity stepper (1..999), and live validation signals.
class LineItemEditorRow extends StatefulWidget {
  const LineItemEditorRow({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final QuoteLineItemEntity item;
  final ValueChanged<QuoteLineItemEntity> onChanged;
  final VoidCallback onRemove;

  @override
  State<LineItemEditorRow> createState() => _LineItemEditorRowState();
}

class _LineItemEditorRowState extends State<LineItemEditorRow> {
  late final TextEditingController _descCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  String? _priceError;
  String? _costError;

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController(text: widget.item.description);
    _unitCtrl = TextEditingController(text: widget.item.unit);
    _priceCtrl = TextEditingController(
      text: widget.item.unitPrice <= 0
          ? ''
          : widget.item.unitPrice.toStringAsFixed(2),
    );
    _costCtrl = TextEditingController(
      text: widget.item.unitCost <= 0
          ? ''
          : widget.item.unitCost.toStringAsFixed(2),
    );
  }

  @override
  void didUpdateWidget(covariant LineItemEditorRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _descCtrl.text = widget.item.description;
      _unitCtrl.text = widget.item.unit;
      _priceCtrl.text = widget.item.unitPrice <= 0
          ? ''
          : widget.item.unitPrice.toStringAsFixed(2);
      _costCtrl.text = widget.item.unitCost <= 0
          ? ''
          : widget.item.unitCost.toStringAsFixed(2);
      _priceError = null;
      _costError = null;
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _unitCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _emitPatch({
    QuoteLineItemCategory? category,
    String? description,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? unitCost,
  }) {
    widget.onChanged(
      widget.item.copyWith(
        category: category,
        description: description,
        quantity: quantity,
        unit: unit,
        unitPrice: unitPrice,
        unitCost: unitCost,
      ),
    );
  }

  void _handleMoneyInput(String raw, {required bool isSell}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        if (isSell) {
          _priceError = null;
        } else {
          _costError = null;
        }
      });
      _emitPatch(unitPrice: isSell ? 0.0 : null, unitCost: isSell ? null : 0.0);
      return;
    }

    final parsed = double.tryParse(trimmed);
    final valid = parsed != null &&
        DomainBounds.isFiniteInRange(
          parsed,
          min: 0.0,
          max: DomainBounds.maxUnitAmount,
        );
    setState(() {
      final msg = valid ? null : 'Invalid';
      if (isSell) {
        _priceError = msg;
      } else {
        _costError = msg;
      }
    });
    // Emit -1.0 sentinel on invalid text so BLoC rejects saving instead of keeping stale value.
    final nextVal = valid ? parsed : -1.0;
    _emitPatch(
      unitPrice: isSell ? nextVal : null,
      unitCost: isSell ? null : nextVal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final lineTotal = CurrencyFormatter.formatUsd(
      item.unitPrice < 0 ? 0.0 : item.lineTotal,
    );
    final qtyDisplay = CurrencyFormatter.formatQuantity(item.quantity);
    final canIncrement = item.quantity < DomainBounds.maxStepperQuantity;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DropdownButtonHideUnderline(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.inset,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
                  ),
                  child: DropdownButton<QuoteLineItemCategory>(
                    value: item.category,
                    isDense: true,
                    style: AppTextStyles.metaMedium,
                    icon:
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                    items: QuoteLineItemCategory.values
                        .map(
                          (cat) => DropdownMenuItem<QuoteLineItemCategory>(
                            value: cat,
                            child: Text(cat.label),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (cat) {
                      if (cat != null) _emitPatch(category: cat);
                    },
                  ),
                ),
              ),
              if (item.sourceSku != null) ...[
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    item.sourceSku!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.monoRef.copyWith(
                      color: AppColors.accentPressed,
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              const SizedBox(width: AppSpacing.s8),
              Text(
                lineTotal,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          TextField(
            controller: _descCtrl,
            maxLength: DomainBounds.maxShortTextLength * 2,
            style: AppTextStyles.body,
            decoration: const InputDecoration(
              hintText: 'Line item description',
              counterText: '',
            ),
            onChanged: (val) => _emitPatch(description: val),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _MiniNumberField(
                  label: 'Sell (\$)',
                  controller: _priceCtrl,
                  errorText: _priceError,
                  onChanged: (raw) => _handleMoneyInput(raw, isSell: true),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                flex: 3,
                child: _MiniNumberField(
                  label: 'Cost (\$)',
                  controller: _costCtrl,
                  errorText: _costError,
                  onChanged: (raw) => _handleMoneyInput(raw, isSell: false),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unit',
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: TextField(
                        controller: _unitCtrl,
                        maxLength: DomainBounds.maxUnitLength,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (val) => _emitPatch(
                          unit: val.trim().isEmpty ? 'ea' : val.trim(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.inset,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Decrease quantity for ${item.description}',
                      child: IconButton(
                        onPressed: item.quantity <= 1
                            ? null
                            : () => _emitPatch(
                                quantity: (item.quantity - 1)
                                    .clamp(1.0, DomainBounds.maxStepperQuantity),
                              ),
                        constraints: const BoxConstraints(
                          minWidth: AppSpacing.minTouchTarget,
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                    ),
                    Semantics(
                      label: 'Quantity $qtyDisplay',
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 28),
                        child: Text(
                          qtyDisplay,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontFeatures: AppTextStyles.tabular,
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Increase quantity for ${item.description}',
                      child: IconButton(
                        onPressed: !canIncrement
                            ? null
                            : () => _emitPatch(
                                quantity: (item.quantity + 1)
                                    .clamp(1.0, DomainBounds.maxStepperQuantity),
                              ),
                        constraints: const BoxConstraints(
                          minWidth: AppSpacing.minTouchTarget,
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label:
                    'Remove ${item.description.isEmpty ? 'line item' : item.description} from quote',
                child: IconButton(
                  onPressed: widget.onRemove,
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTouchTarget,
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniNumberField extends StatelessWidget {
  const _MiniNumberField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.meta.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: TextField(
            controller: controller,
            maxLength: 12,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textPrimary,
              fontFeatures: AppTextStyles.tabular,
            ),
            decoration: InputDecoration(
              hintText: '0.00',
              errorText: errorText,
              counterText: '',
              errorStyle: AppTextStyles.meta.copyWith(
                color: AppColors.statusDeclined,
                fontSize: 11,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
