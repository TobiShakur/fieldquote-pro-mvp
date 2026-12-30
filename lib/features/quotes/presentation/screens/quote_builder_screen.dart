import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/field_text_field.dart';
import '../../../catalog/domain/entities/catalog_item_entity.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../../../clients/domain/repositories/clients_repository.dart';
import '../../../clients/presentation/bloc/clients_bloc.dart';
import '../../../clients/presentation/widgets/client_form_sheet.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_line_item_category.dart';
import '../../domain/repositories/quotes_repository.dart';
import '../bloc/quote_builder_actions.dart';
import '../bloc/quote_builder_bloc.dart';
import '../bloc/quote_builder_state.dart';
import '../bloc/quotes_actions.dart';
import '../bloc/quotes_bloc.dart';
import '../widgets/line_item_editor_row.dart';
import '../widgets/pricebook_picker_sheet.dart';
import '../widgets/quote_totals_margin_panel.dart';

/// Full-height modal Quote Builder sheet isolated with its own [QuoteBuilderBloc].
class QuoteBuilderScreen extends StatefulWidget {
  const QuoteBuilderScreen({super.key});

  static Future<QuoteEntity?> show(
    BuildContext context, {
    QuoteEntity? editingDraft,
    String? preselectedClientId,
    CatalogItemEntity? initialCatalogItem,
  }) async {
    final quotesRepo = context.read<QuotesRepository>();
    final clientsRepo = context.read<ClientsRepository>();
    final catalogRepo = context.read<CatalogRepository>();
    final clientsBloc = context.read<ClientsBloc>();
    final quotesBloc = context.read<QuotesBloc>();

    final result = await showModalBottomSheet<({QuoteEntity quote, bool openPreview})>(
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
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<ClientsBloc>.value(value: clientsBloc),
          BlocProvider<QuoteBuilderBloc>(
            create: (_) => QuoteBuilderBloc(
              quotesRepository: quotesRepo,
              clientsRepository: clientsRepo,
              catalogRepository: catalogRepo,
            )..add(
              InitQuoteBuilderAction(
                editingDraft: editingDraft,
                preselectedClientId: preselectedClientId,
                initialCatalogItem: initialCatalogItem,
              ),
            ),
          ),
        ],
        child: const QuoteBuilderScreen(),
      ),
    );

    if (result != null && result.openPreview && !quotesBloc.isClosed) {
      quotesBloc.add(OpenQuotePdfPreviewAction(result.quote.id));
    }
    return result?.quote;
  }

  @override
  State<QuoteBuilderScreen> createState() => _QuoteBuilderScreenState();
}

class _QuoteBuilderScreenState extends State<QuoteBuilderScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _siteCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final TextEditingController _discountCtrl = TextEditingController();
  final TextEditingController _taxCtrl = TextEditingController();
  final TextEditingController _validDaysCtrl = TextEditingController();
  String? _discountError;
  String? _taxError;
  String? _validDaysError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _siteCtrl.dispose();
    _notesCtrl.dispose();
    _discountCtrl.dispose();
    _taxCtrl.dispose();
    _validDaysCtrl.dispose();
    super.dispose();
  }

  void _hydrateControllers(QuoteBuilderState state) {
    _titleCtrl.text = state.title;
    _siteCtrl.text = state.siteAddress;
    _notesCtrl.text = state.notes;
    _discountCtrl.text = state.discountPercent <= 0
        ? ''
        : state.discountPercent.toStringAsFixed(1).replaceFirst('.0', '');
    _taxCtrl.text = state.taxPercent.toStringAsFixed(2);
    _validDaysCtrl.text = state.validUntilDays.toString();
  }

  void _onDiscountChanged(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() => _discountError = null);
      context
          .read<QuoteBuilderBloc>()
          .add(const UpdateBuilderMetaAction(discountPercent: 0));
      return;
    }
    final parsed = double.tryParse(trimmed);
    final valid = parsed != null &&
        DomainBounds.isFiniteInRange(parsed, min: 0, max: 100);
    setState(() => _discountError = valid ? null : '0–100%');
    context.read<QuoteBuilderBloc>().add(
      UpdateBuilderMetaAction(discountPercent: valid ? parsed : (parsed ?? -1)),
    );
  }

  void _onTaxChanged(String raw) {
    final trimmed = raw.trim();
    final parsed = trimmed.isEmpty ? null : double.tryParse(trimmed);
    final valid = parsed != null &&
        DomainBounds.isFiniteInRange(parsed, min: 0, max: 50);
    setState(() => _taxError = valid ? null : '0–50%');
    context.read<QuoteBuilderBloc>().add(
      UpdateBuilderMetaAction(taxPercent: valid ? parsed : (parsed ?? -1)),
    );
  }

  void _onValidDaysChanged(String raw) {
    final trimmed = raw.trim();
    final parsed = trimmed.isEmpty ? null : int.tryParse(trimmed);
    final valid = parsed != null && parsed >= 1 && parsed <= 365;
    setState(() => _validDaysError = valid ? null : '1–365');
    context.read<QuoteBuilderBloc>().add(
      UpdateBuilderMetaAction(validUntilDays: valid ? parsed : (parsed ?? 0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return MultiBlocListener(
      listeners: [
        BlocListener<QuoteBuilderBloc, QuoteBuilderState>(
          listenWhen: (prev, curr) => !prev.isInitialized && curr.isInitialized,
          listener: (_, state) => _hydrateControllers(state),
        ),
        BlocListener<QuoteBuilderBloc, QuoteBuilderState>(
          listenWhen: (prev, curr) =>
              curr.error != null &&
              curr.showErrorDialog &&
              prev.errorSequence != curr.errorSequence,
          listener: (context, state) async {
            final error = state.error;
            if (error == null) return;
            await showFieldQuoteErrorDialog(context, error);
            if (context.mounted) {
              context
                  .read<QuoteBuilderBloc>()
                  .add(const ClearBuilderErrorAction());
            }
          },
        ),
        BlocListener<QuoteBuilderBloc, QuoteBuilderState>(
          listenWhen: (prev, curr) =>
              prev.isSavedSuccess != curr.isSavedSuccess &&
              curr.isSavedSuccess &&
              curr.savedQuote != null,
          listener: (context, state) {
            Navigator.of(context).pop((
              quote: state.savedQuote!,
              openPreview: state.openPreviewAfterSave,
            ));
          },
        ),
        BlocListener<QuoteBuilderBloc, QuoteBuilderState>(
          listenWhen: (prev, curr) =>
              prev.siteAddress != curr.siteAddress && curr.isInitialized,
          listener: (context, state) {
            if (_siteCtrl.text != state.siteAddress) {
              _siteCtrl.text = state.siteAddress;
            }
          },
        ),
      ],
      child: BlocBuilder<QuoteBuilderBloc, QuoteBuilderState>(
        buildWhen: (prev, curr) =>
            prev.isInitialized != curr.isInitialized ||
            prev.editingQuoteId != curr.editingQuoteId ||
            prev.editingQuoteNumber != curr.editingQuoteNumber ||
            prev.selectedClientId != curr.selectedClientId ||
            prev.availableClients != curr.availableClients ||
            prev.availableCatalogItems != curr.availableCatalogItems ||
            prev.items != curr.items ||
            prev.totals != curr.totals ||
            prev.discountPercent != curr.discountPercent ||
            prev.taxPercent != curr.taxPercent ||
            prev.targetMarginPercent != curr.targetMarginPercent ||
            prev.isSaving != curr.isSaving,
        builder: (context, state) {
          final isEditing = state.editingQuoteId != null;

          return Padding(
            padding: EdgeInsets.only(bottom: viewInsets),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.92,
              child: Column(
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
                          label: 'Close quote builder',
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
                            isEditing
                                ? 'Edit ${state.editingQuoteNumber ?? 'draft'}'
                                : 'New quote',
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                        vertical: AppSpacing.s12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Client',
                                style: AppTextStyles.fieldLabel,
                              ),
                              Semantics(
                                button: true,
                                label: 'Add new client inline',
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final created =
                                        await ClientFormSheet.show(context);
                                    if (created != null && context.mounted) {
                                      context.read<QuoteBuilderBloc>().add(
                                        SelectBuilderClientAction(created.id),
                                      );
                                    }
                                  },
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(44, 36),
                                    foregroundColor: AppColors.accent,
                                    textStyle: AppTextStyles.metaMedium,
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                  label: const Text('New client'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          DropdownButtonFormField<String>(
                            initialValue: state.availableClients.any(
                              (c) => c.client.id == state.selectedClientId,
                            )
                                ? state.selectedClientId
                                : null,
                            isExpanded: true,
                            hint: const Text('Select a client'),
                            items: state.availableClients
                                .map(
                                  (summary) => DropdownMenuItem<String>(
                                    value: summary.client.id,
                                    child: Text(
                                      summary.client.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<QuoteBuilderBloc>()
                                    .add(SelectBuilderClientAction(value));
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          FieldTextField(
                            label: 'Project title',
                            controller: _titleCtrl,
                            maxLength: DomainBounds.maxShortTextLength * 2,
                            hintText: 'Rooftop RTU retrofit',
                            onChanged: (val) => context
                                .read<QuoteBuilderBloc>()
                                .add(UpdateBuilderMetaAction(title: val)),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          FieldTextField(
                            label: 'Job site address',
                            controller: _siteCtrl,
                            maxLength: DomainBounds.maxShortTextLength * 2,
                            hintText: '410 Pier Rd, Austin, TX 78701',
                            onChanged: (val) => context
                                .read<QuoteBuilderBloc>()
                                .add(UpdateBuilderMetaAction(siteAddress: val)),
                          ),
                          const SizedBox(height: AppSpacing.s16),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Line items (${state.items.length})',
                                  style: AppTextStyles.sectionHeading,
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: 'Insert item from pricebook',
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final picked =
                                        await PricebookPickerSheet.show(
                                      context,
                                      items: state.availableCatalogItems,
                                    );
                                    if (picked != null && context.mounted) {
                                      context
                                          .read<QuoteBuilderBloc>()
                                          .add(InsertCatalogItemAction(picked));
                                    }
                                  },
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(
                                      AppSpacing.minTouchTarget,
                                      AppSpacing.minTouchTarget,
                                    ),
                                    foregroundColor: AppColors.accent,
                                    textStyle: AppTextStyles.metaMedium,
                                  ),
                                  icon: const Icon(
                                    Icons.inventory_2_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Pricebook'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          if (state.items.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.s16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusCard,
                                ),
                                border: Border.all(color: AppColors.hairline),
                              ),
                              child: const Text(
                                'No line items yet. Insert from your pricebook or add a custom row below.',
                                style: AppTextStyles.caption,
                              ),
                            )
                          else
                            ...state.items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.s8,
                                ),
                                child: LineItemEditorRow(
                                  key: ValueKey<String>(item.id),
                                  item: item,
                                  onChanged: (updated) => context
                                      .read<QuoteBuilderBloc>()
                                      .add(UpdateLineItemAction(updated)),
                                  onRemove: () => context
                                      .read<QuoteBuilderBloc>()
                                      .add(RemoveLineItemAction(item.id)),
                                ),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.s8),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              FieldButton.secondary(
                                label: 'Add labor',
                                compact: true,
                                icon: Icons.add_rounded,
                                onPressed: () => context
                                    .read<QuoteBuilderBloc>()
                                    .add(
                                      const AddBlankLineItemAction(
                                        QuoteLineItemCategory.labor,
                                      ),
                                    ),
                              ),
                              FieldButton.secondary(
                                label: 'Add material',
                                compact: true,
                                icon: Icons.add_rounded,
                                onPressed: () => context
                                    .read<QuoteBuilderBloc>()
                                    .add(
                                      const AddBlankLineItemAction(
                                        QuoteLineItemCategory.material,
                                      ),
                                    ),
                              ),
                              FieldButton.secondary(
                                label: 'Add equipment',
                                compact: true,
                                icon: Icons.add_rounded,
                                onPressed: () => context
                                    .read<QuoteBuilderBloc>()
                                    .add(
                                      const AddBlankLineItemAction(
                                        QuoteLineItemCategory.equipment,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: FieldTextField(
                                  label: 'Discount (%)',
                                  controller: _discountCtrl,
                                  hintText: '0',
                                  errorText: _discountError,
                                  maxLength: 6,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  tabular: true,
                                  onChanged: _onDiscountChanged,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: FieldTextField(
                                  label: 'Tax (%)',
                                  controller: _taxCtrl,
                                  hintText: '8.25',
                                  errorText: _taxError,
                                  maxLength: 6,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  tabular: true,
                                  onChanged: _onTaxChanged,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: FieldTextField(
                                  label: 'Valid (days)',
                                  controller: _validDaysCtrl,
                                  hintText: '14',
                                  errorText: _validDaysError,
                                  maxLength: 3,
                                  keyboardType: TextInputType.number,
                                  tabular: true,
                                  onChanged: _onValidDaysChanged,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          FieldTextField(
                            label: 'Notes & exclusions',
                            controller: _notesCtrl,
                            maxLength: DomainBounds.maxLongTextLength,
                            hintText: 'Warranty, access window, exclusions',
                            maxLines: 3,
                            onChanged: (val) => context
                                .read<QuoteBuilderBloc>()
                                .add(UpdateBuilderMetaAction(notes: val)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  QuoteTotalsMarginPanel(
                    totals: state.totals,
                    discountPercent: state.discountPercent,
                    taxPercent: state.taxPercent,
                    targetMarginPercent: state.targetMarginPercent,
                    isSaving: state.isSaving,
                    onSave: () => context
                        .read<QuoteBuilderBloc>()
                        .add(const SubmitQuoteDraftAction(openPreview: false)),
                    onPreviewPdf: () => context
                        .read<QuoteBuilderBloc>()
                        .add(const SubmitQuoteDraftAction(openPreview: true)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
