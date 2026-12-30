import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/architectural_card.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/field_text_field.dart';
import '../../domain/entities/business_profile_entity.dart';
import '../bloc/catalog_actions.dart';
import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_state.dart';

/// Editable Business Profile card mirrored live into previews and generated PDFs.
class BusinessProfileForm extends StatefulWidget {
  const BusinessProfileForm({
    super.key,
    required this.profile,
    this.isSaving = false,
  });

  final BusinessProfileEntity profile;
  final bool isSaving;

  @override
  State<BusinessProfileForm> createState() => _BusinessProfileFormState();
}

class _BusinessProfileFormState extends State<BusinessProfileForm> {
  late final TextEditingController _companyCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _taxCtrl;
  late final TextEditingController _validDaysCtrl;
  late final TextEditingController _targetMarginCtrl;
  late final TextEditingController _termsCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _companyCtrl = TextEditingController(text: p.companyName);
    _taglineCtrl = TextEditingController(text: p.tradeTagline);
    _licenseCtrl = TextEditingController(text: p.licenseNumber);
    _emailCtrl = TextEditingController(text: p.email);
    _phoneCtrl = TextEditingController(text: p.phone);
    _addressCtrl = TextEditingController(text: p.address);
    _taxCtrl = TextEditingController(
      text: p.defaultTaxPercent.toStringAsFixed(2),
    );
    _validDaysCtrl = TextEditingController(
      text: p.defaultValidUntilDays.toString(),
    );
    _targetMarginCtrl = TextEditingController(
      text: p.targetMarginPercent.round().toString(),
    );
    _termsCtrl = TextEditingController(text: p.paymentTerms);
  }

  @override
  void didUpdateWidget(covariant BusinessProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile != widget.profile) {
      final p = widget.profile;
      _syncController(_companyCtrl, p.companyName);
      _syncController(_taglineCtrl, p.tradeTagline);
      _syncController(_licenseCtrl, p.licenseNumber);
      _syncController(_emailCtrl, p.email);
      _syncController(_phoneCtrl, p.phone);
      _syncController(_addressCtrl, p.address);
      _syncController(_taxCtrl, p.defaultTaxPercent.toStringAsFixed(2));
      _syncController(_validDaysCtrl, p.defaultValidUntilDays.toString());
      _syncController(_targetMarginCtrl, p.targetMarginPercent.round().toString());
      _syncController(_termsCtrl, p.paymentTerms);
    }
  }

  void _syncController(TextEditingController ctrl, String value) {
    if (ctrl.text != value) {
      ctrl.text = value;
    }
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _taglineCtrl.dispose();
    _licenseCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _taxCtrl.dispose();
    _validDaysCtrl.dispose();
    _targetMarginCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final tax = double.tryParse(_taxCtrl.text.trim()) ?? -1;
    final days = int.tryParse(_validDaysCtrl.text.trim()) ?? 0;
    final margin = double.tryParse(_targetMarginCtrl.text.trim()) ?? -1;
    final updated = BusinessProfileEntity(
      companyName: _companyCtrl.text,
      tradeTagline: _taglineCtrl.text,
      licenseNumber: _licenseCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      address: _addressCtrl.text,
      defaultTaxPercent: tax,
      defaultValidUntilDays: days,
      targetMarginPercent: margin,
      paymentTerms: _termsCtrl.text,
    );
    context.read<CatalogBloc>().add(SaveBusinessProfileAction(updated));
  }

  @override
  Widget build(BuildContext context) {
    return ArchitecturalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                size: 16,
                color: AppColors.accent,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  'Reflected immediately inside previews and generated PDFs.',
                  style: AppTextStyles.meta.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          const Divider(color: AppColors.hairline),
          const SizedBox(height: AppSpacing.s16),
          Text('Company details', style: AppTextStyles.sectionHeading),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(label: 'Business name', controller: _companyCtrl),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(label: 'Trade specialty', controller: _taglineCtrl),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(
            label: 'License number',
            controller: _licenseCtrl,
            mono: true,
          ),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(
            label: 'Email',
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(
            label: 'Phone',
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            tabular: true,
          ),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(label: 'Office address', controller: _addressCtrl),
          const SizedBox(height: AppSpacing.s20),
          const Divider(color: AppColors.hairline),
          const SizedBox(height: AppSpacing.s16),
          Text('Estimate defaults', style: AppTextStyles.sectionHeading),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: FieldTextField(
                  label: 'Tax rate (%)',
                  controller: _taxCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  tabular: true,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: FieldTextField(
                  label: 'Validity (days)',
                  controller: _validDaysCtrl,
                  keyboardType: TextInputType.number,
                  tabular: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(
            label: 'Target margin (%)',
            controller: _targetMarginCtrl,
            keyboardType: TextInputType.number,
            tabular: true,
          ),
          const SizedBox(height: AppSpacing.s12),
          FieldTextField(
            label: 'Payment terms',
            controller: _termsCtrl,
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.s20),
          FieldButton.primary(
            label: 'Save profile',
            isLoading: widget.isSaving,
            expand: true,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

/// Modal sheet wrapper around [BusinessProfileForm] opened from Today header.
class BusinessProfileSheet extends StatelessWidget {
  const BusinessProfileSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<CatalogBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: AppColors.scrim,
      backgroundColor: AppColors.ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const BusinessProfileSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CatalogBloc, CatalogState>(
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
      child: DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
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
                  label: 'Close business profile',
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTouchTarget,
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Business profile',
                    style: AppTextStyles.sheetTitle,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: AppSpacing.minTouchTarget),
              ],
            ),
          ),
          const Divider(color: AppColors.hairline),
          Expanded(
            child: BlocBuilder<CatalogBloc, CatalogState>(
              buildWhen: (prev, curr) =>
                  prev.profile != curr.profile ||
                  prev.isSavingProfile != curr.isSavingProfile,
              builder: (context, state) {
                final profile = state.profile;
                if (profile == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s16,
                    MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
                  ),
                  child: BusinessProfileForm(
                    profile: profile,
                    isSaving: state.isSavingProfile,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    );
  }
}
