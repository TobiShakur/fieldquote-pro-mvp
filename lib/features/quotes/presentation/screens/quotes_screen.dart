import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_dialog.dart';
import '../../../../core/widgets/field_button.dart';
import '../bloc/quotes_actions.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_state.dart';
import '../widgets/quote_card.dart';
import '../widgets/quote_document_preview_sheet.dart';
import '../widgets/quote_filter_rail.dart';
import 'quote_builder_screen.dart';

/// Tab 2 — Filterable quote pipeline with live transitions, PDF export, and copy summary.
class QuotesScreen extends StatefulWidget {
  const QuotesScreen({super.key});

  @override
  State<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends State<QuotesScreen> {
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
        BlocListener<QuotesBloc, QuotesState>(
          listenWhen: (prev, curr) =>
              prev.error != curr.error && curr.error != null,
          listener: (context, state) async {
            final error = state.error;
            if (error == null) return;
            await showFieldQuoteErrorDialog(context, error);
            if (context.mounted) {
              context.read<QuotesBloc>().add(const ClearQuotesErrorAction());
            }
          },
        ),
        BlocListener<QuotesBloc, QuotesState>(
          listenWhen: (prev, curr) =>
              prev.clipboardPayload != curr.clipboardPayload &&
              curr.clipboardPayload != null,
          listener: (context, state) async {
            final text = state.clipboardPayload;
            if (text == null) return;
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              final msg =
                  state.feedbackMessage ?? 'Quote summary copied to clipboard.';
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(msg)));
              context.read<QuotesBloc>().add(const ClearQuoteToastAction());
            }
          },
        ),
        BlocListener<QuotesBloc, QuotesState>(
          listenWhen: (prev, curr) =>
              curr.clipboardPayload == null &&
              prev.feedbackMessage != curr.feedbackMessage &&
              curr.feedbackMessage != null,
          listener: (context, state) {
            final msg = state.feedbackMessage;
            if (msg == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
            context.read<QuotesBloc>().add(const ClearQuoteToastAction());
          },
        ),
        BlocListener<QuotesBloc, QuotesState>(
          listenWhen: (prev, curr) =>
              prev.previewPdf != curr.previewPdf &&
              curr.previewPdf != null &&
              curr.previewQuote != null &&
              curr.previewClient != null &&
              curr.previewProfile != null,
          listener: (context, state) {
            QuoteDocumentPreviewSheet.show(
              context,
              quote: state.previewQuote!,
              client: state.previewClient!,
              profile: state.previewProfile!,
              pdf: state.previewPdf!,
            );
          },
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: Column(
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
                    child: Text('Quotes', style: AppTextStyles.pageTitle),
                  ),
                  FieldButton.primary(
                    label: 'New quote',
                    icon: Icons.add_rounded,
                    compact: true,
                    onPressed: () => QuoteBuilderScreen.show(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              child: Semantics(
                textField: true,
                label: 'Search quote ID or client',
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (value) => context
                      .read<QuotesBloc>()
                      .add(UpdateQuoteSearchAction(value)),
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: 'Search quote ID or client',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.iconMuted,
                    ),
                    suffixIcon: BlocBuilder<QuotesBloc, QuotesState>(
                      buildWhen: (prev, curr) =>
                          prev.searchQuery.isEmpty != curr.searchQuery.isEmpty,
                      builder: (context, state) {
                        if (state.searchQuery.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Semantics(
                          button: true,
                          label: 'Clear search',
                          child: IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              context
                                  .read<QuotesBloc>()
                                  .add(const UpdateQuoteSearchAction(''));
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            BlocBuilder<QuotesBloc, QuotesState>(
              buildWhen: (prev, curr) =>
                  prev.activeFilter != curr.activeFilter ||
                  prev.quotes != curr.quotes,
              builder: (context, state) => QuoteFilterRail(
                activeFilter: state.activeFilter,
                statusCounts: state.statusCounts,
                onSelect: (status) => context
                    .read<QuotesBloc>()
                    .add(SelectQuoteStatusFilterAction(status)),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            const Divider(color: AppColors.hairline),
            Expanded(
              child: BlocBuilder<QuotesBloc, QuotesState>(
                buildWhen: (prev, curr) =>
                    prev.quotes != curr.quotes ||
                    prev.activeFilter != curr.activeFilter ||
                    prev.searchQuery != curr.searchQuery ||
                    prev.targetMarginPercent != curr.targetMarginPercent ||
                    prev.isLoading != curr.isLoading ||
                    prev.processingQuoteId != curr.processingQuoteId,
                builder: (context, state) {
                  final list = state.filteredQuotes;
                  if (state.isLoading && state.quotes.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: List<Widget>.generate(
                        3,
                        (_) => Container(
                          height: 132,
                          margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                          decoration: BoxDecoration(
                            color: AppColors.inset,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusCardLarge,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (list.isEmpty) {
                    final hasFilter = state.activeFilter != null ||
                        state.searchQuery.trim().isNotEmpty;
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: [
                        EmptyStateView(
                          icon: Icons.description_rounded,
                          title: hasFilter
                              ? 'No quotes match your filter'
                              : 'No quotes yet',
                          message: hasFilter
                              ? 'Reset filters or create a new estimate.'
                              : 'Create an estimate from your pricebook to preview and download a PDF.',
                          actionLabel: hasFilter ? 'Reset filter' : 'New quote',
                          onAction: () {
                            if (hasFilter) {
                              _searchCtrl.clear();
                              context
                                  .read<QuotesBloc>()
                                  .add(const UpdateQuoteSearchAction(''));
                              context
                                  .read<QuotesBloc>()
                                  .add(const SelectQuoteStatusFilterAction(null));
                            } else {
                              QuoteBuilderScreen.show(context);
                            }
                          },
                          secondaryLabel: hasFilter ? 'New quote' : null,
                          onSecondary: hasFilter
                              ? () => QuoteBuilderScreen.show(context)
                              : null,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s12,
                      AppSpacing.s16,
                      AppSpacing.bottomNavHeight + safeBottom + AppSpacing.s24,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s12),
                    itemBuilder: (context, index) {
                      final quote = list[index];
                      final isProcessing = state.processingQuoteId == quote.id;
                      final anyProcessing = state.processingQuoteId != null ||
                          state.isGeneratingPdf;
                      return QuoteCard(
                        quote: quote,
                        targetMarginPercent: state.targetMarginPercent,
                        isProcessing: isProcessing,
                        disableActions: anyProcessing && !isProcessing,
                        onPreviewPdf: () => context
                            .read<QuotesBloc>()
                            .add(OpenQuotePdfPreviewAction(quote.id)),
                        onCopySummary: () => context
                            .read<QuotesBloc>()
                            .add(CopyQuoteSummaryAction(quote.id)),
                        onDuplicateQuote: () => context
                            .read<QuotesBloc>()
                            .add(DuplicateQuoteAction(quote.id)),
                        onEditDraft: () => QuoteBuilderScreen.show(
                          context,
                          editingDraft: quote,
                        ),
                        onTransitionStatus: (target) => context
                            .read<QuotesBloc>()
                            .add(
                              TransitionQuoteStatusAction(
                                quoteId: quote.id,
                                target: target,
                              ),
                            ),
                        onScheduleJob: () => context
                            .read<QuotesBloc>()
                            .add(ScheduleJobFromQuoteAction(quoteId: quote.id)),
                        onDeleteDraft: () =>
                            _confirmDeleteDraft(context, quote.id, quote.quoteNumber),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    String quoteId,
    String quoteNumber,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCardLarge),
          side: const BorderSide(color: AppColors.hairline),
        ),
        title: Text('Delete $quoteNumber', style: AppTextStyles.sheetTitle),
        content: Text(
          'This removes the draft estimate permanently. Approved and sent quotes are unaffected.',
          style: AppTextStyles.bodySecondary,
        ),
        actions: [
          FieldButton.secondary(
            label: 'Keep draft',
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          FieldButton.destructive(
            label: 'Delete draft',
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<QuotesBloc>().add(DeleteDraftQuoteAction(quoteId));
    }
  }
}
