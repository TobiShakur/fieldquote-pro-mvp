import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/field_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../catalog/domain/entities/business_profile_entity.dart';
import '../../../clients/domain/entities/client_entity.dart';
import '../../domain/entities/pdf_document_result.dart';
import '../../domain/entities/quote_entity.dart';
import '../bloc/quotes_actions.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_state.dart';

/// Customer-facing Quote Document Preview modal sheet styled as US Letter paper.
///
/// Strictly omits all internal cost, gross profit, and margin percentage data
/// so contractors can safely hand their device to clients on site.
class QuoteDocumentPreviewSheet extends StatelessWidget {
  const QuoteDocumentPreviewSheet({
    super.key,
    required this.quote,
    required this.client,
    required this.profile,
    required this.pdf,
  });

  final QuoteEntity quote;
  final ClientEntity client;
  final BusinessProfileEntity profile;
  final PdfDocumentResult pdf;

  static Future<void> show(
    BuildContext context, {
    required QuoteEntity quote,
    required ClientEntity client,
    required BusinessProfileEntity profile,
    required PdfDocumentResult pdf,
  }) {
    final bloc = context.read<QuotesBloc>();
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
        value: bloc,
        child: QuoteDocumentPreviewSheet(
          quote: quote,
          client: client,
          profile: profile,
          pdf: pdf,
        ),
      ),
    ).whenComplete(() {
      if (!bloc.isClosed) {
        bloc.add(const CloseQuotePdfPreviewAction());
      }
    });
  }

  /// Replaces spaces inside phone numbers and before US ZIP codes with non-breaking spaces.
  static String _noBreakPhone(String phone) => phone.replaceAll(' ', '\u00A0');

  static String _noBreakAddress(String address) => address.replaceAllMapped(
    RegExp(r'\b([A-Z]{2})\s+(\d{5}(?:-\d{4})?)\b'),
    (m) => '${m[1]}\u00A0${m[2]}',
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuotesBloc, QuotesState>(
      buildWhen: (prev, curr) =>
          prev.isDownloadingPdf != curr.isDownloadingPdf ||
          prev.previewQuote != curr.previewQuote ||
          prev.previewProfile != curr.previewProfile ||
          prev.previewClient != curr.previewClient ||
          prev.previewPdf != curr.previewPdf,
      builder: (context, state) {
        final activeQuote = state.previewQuote ?? quote;
        final activeClient = state.previewClient ?? client;
        final activeProfile = state.previewProfile ?? profile;
        final activePdf = state.previewPdf ?? pdf;
        final pageWord = activePdf.pageCount == 1 ? 'page' : 'pages';
        final showDistinctContact = activeClient.contactName.trim().isNotEmpty &&
            activeClient.contactName.trim().toLowerCase() !=
                activeClient.name.trim().toLowerCase();

        return DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.6,
          maxChildSize: 0.96,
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
              // True-centered quote ID inside modal app bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: 2,
                ),
                child: SizedBox(
                  height: AppSpacing.minTouchTarget,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Semantics(
                          button: true,
                          label: 'Close PDF preview',
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.minTouchTarget,
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                        ),
                      ),
                      Semantics(
                        header: true,
                        label:
                            'Estimate preview for quote ${activeQuote.quoteNumber}, total ${CurrencyFormatter.formatUsd(activeQuote.totals.grandTotal)}',
                        child: Text(
                          activeQuote.quoteNumber,
                          style: AppTextStyles.monoId.copyWith(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.s8),
                          child: StatusBadge.fromQuoteStatus(activeQuote.status),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(color: AppColors.hairline, height: 1),

              // Inset preview well holding crisp architectural paper sheet
              Expanded(
                child: ColoredBox(
                  color: AppColors.inset,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPaper),
                            border: Border.all(color: AppColors.hairline),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: AppColors.shadowPaper,
                                blurRadius: 24,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Warm drafting letterhead band — Row 1 brand + Estimate/ID, full-width meta below
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s12,
                                  vertical: AppSpacing.s12,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.paperBand,
                                  border: Border(
                                    top: BorderSide(
                                      color: AppColors.accent,
                                      width: 3,
                                    ),
                                    bottom: BorderSide(
                                      color: AppColors.hairline,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            activeProfile.companyName,
                                            style: AppTextStyles.bodyMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.s8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            const Text(
                                              'Estimate',
                                              style: AppTextStyles.pdfDocTitle,
                                            ),
                                            Text(
                                              activeQuote.quoteNumber,
                                              style: AppTextStyles.monoId
                                                  .copyWith(
                                                    color:
                                                        AppColors.accentPressed,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    if (activeProfile
                                        .tradeTagline.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        activeProfile.tradeTagline,
                                        style: AppTextStyles.meta.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      activeProfile.licenseNumber,
                                      style: AppTextStyles.monoRef.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _noBreakAddress(activeProfile.address),
                                      style: AppTextStyles.meta.copyWith(
                                        fontSize: 11,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${activeProfile.email} · ${_noBreakPhone(activeProfile.phone)}',
                                      style: AppTextStyles.meta.copyWith(
                                        fontSize: 11,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.s12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: AppSpacing.s12,
                                      runSpacing: 2,
                                      children: [
                                        Text(
                                          'Issued ${DateFormatter.formatFullDate(activeQuote.issuedAt)}',
                                          style: AppTextStyles.meta.copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                        Text(
                                          'Valid until ${DateFormatter.formatFullDate(activeQuote.validUntilDate)}',
                                          style: AppTextStyles.meta.copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Prepared for',
                                      style: AppTextStyles.meta.copyWith(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      activeClient.name,
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                    if (showDistinctContact)
                                      Text(
                                        activeClient.contactName,
                                        style: AppTextStyles.meta.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    Text(
                                      _noBreakAddress(
                                        activeQuote.siteAddress.isEmpty
                                            ? activeClient.propertyAddress
                                            : activeQuote.siteAddress,
                                      ),
                                      style: AppTextStyles.meta.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      activeQuote.title,
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Customer-facing itemized ledger table
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s8,
                                        vertical: 5,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.paperBand,
                                        border: Border(
                                          top: BorderSide(
                                            color: AppColors.hairline,
                                          ),
                                          bottom: BorderSide(
                                            color: AppColors.hairline,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 5,
                                            child: Text(
                                              'Description',
                                              style: AppTextStyles.metaMedium
                                                  .copyWith(fontSize: 11),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
                                            child: Text(
                                              'Qty',
                                              textAlign: TextAlign.right,
                                              style: AppTextStyles.metaMedium
                                                  .copyWith(fontSize: 11),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              'Rate',
                                              textAlign: TextAlign.right,
                                              style: AppTextStyles.metaMedium
                                                  .copyWith(fontSize: 11),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              'Total',
                                              textAlign: TextAlign.right,
                                              style: AppTextStyles.metaMedium
                                                  .copyWith(fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ...activeQuote.items.map((item) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s8,
                                          vertical: 6,
                                        ),
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: AppColors.hairline,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              flex: 5,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.description,
                                                    style: AppTextStyles.pdfBody
                                                        .copyWith(fontSize: 11),
                                                  ),
                                                  Text(
                                                    '${item.category.label} · ${item.unit}',
                                                    style: AppTextStyles.meta
                                                        .copyWith(fontSize: 11),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Text(
                                                CurrencyFormatter
                                                    .formatQuantity(
                                                  item.quantity,
                                                ),
                                                textAlign: TextAlign.right,
                                                style: AppTextStyles.pdfBody
                                                    .copyWith(fontSize: 11),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                CurrencyFormatter.formatUsd(
                                                  item.unitPrice,
                                                ),
                                                textAlign: TextAlign.right,
                                                style: AppTextStyles.pdfBody
                                                    .copyWith(fontSize: 11),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                CurrencyFormatter.formatUsd(
                                                  item.lineTotal,
                                                ),
                                                textAlign: TextAlign.right,
                                                style: AppTextStyles.pdfBody
                                                    .copyWith(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: 10),

                                    // Customer totals block — cleanly visible above the fold
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 260),
                                        child: Column(
                                          children: [
                                            _PaperTotalRow(
                                              label: 'Subtotal',
                                              amount:
                                                  CurrencyFormatter.formatUsd(
                                                activeQuote.totals.subtotal,
                                              ),
                                            ),
                                            if (activeQuote.discountPercent >
                                                0) ...[
                                              const SizedBox(height: 2),
                                              _PaperTotalRow(
                                                label:
                                                    'Discount (${CurrencyFormatter.formatPercent(activeQuote.discountPercent, maxDecimals: 2)})',
                                                amount:
                                                    '-${CurrencyFormatter.formatUsd(activeQuote.totals.discountAmount)}',
                                              ),
                                            ],
                                            const SizedBox(height: 2),
                                            _PaperTotalRow(
                                              label:
                                                  'Tax (${CurrencyFormatter.formatPercent(activeQuote.taxPercent, maxDecimals: 2)})',
                                              amount:
                                                  CurrencyFormatter.formatUsd(
                                                activeQuote.totals.taxAmount,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 1.5,
                                              color: AppColors.accent,
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Total due',
                                                    style: AppTextStyles
                                                        .bodyMedium
                                                        .copyWith(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.accent,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.s8,
                                                ),
                                                Text(
                                                  CurrencyFormatter.formatUsd(
                                                    activeQuote
                                                        .totals.grandTotal,
                                                  ),
                                                  style: AppTextStyles
                                                      .bodyMedium
                                                      .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontFeatures:
                                                            AppTextStyles
                                                                .tabular,
                                                        color: AppColors.accent,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    if (activeQuote.notes.isNotEmpty) ...[
                                      Text(
                                        'Scope notes',
                                        style: AppTextStyles.metaMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        activeQuote.notes,
                                        style: AppTextStyles.meta.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                    Text(
                                      'Payment terms',
                                      style: AppTextStyles.metaMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      activeProfile.paymentTerms,
                                      style: AppTextStyles.meta.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s20),

                                    Text(
                                      'Client acceptance',
                                      style: AppTextStyles.metaMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.s20),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 1,
                                                color: AppColors.textPrimary,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Authorized signature',
                                                style: AppTextStyles.meta
                                                    .copyWith(fontSize: 11),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.s16),
                                        Expanded(
                                          flex: 1,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 1,
                                                color: AppColors.textPrimary,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Date',
                                                style: AppTextStyles.meta
                                                    .copyWith(fontSize: 11),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPaper),
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: Text(
                            'PDF ready · ${activePdf.formattedSize} · ${activePdf.pageCount} $pageWord · ${activePdf.fileName}',
                            style: AppTextStyles.monoRef,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Sticky toolbar
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s12,
                  AppSpacing.s16,
                  AppSpacing.s12,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: FieldButton.secondary(
                          label: 'Copy summary',
                          icon: Icons.content_copy_rounded,
                          onPressed: () => context
                              .read<QuotesBloc>()
                              .add(CopyQuoteSummaryAction(activeQuote.id)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: FieldButton.primary(
                          label: 'Download PDF',
                          icon: Icons.download_rounded,
                          isLoading: state.isDownloadingPdf,
                          onPressed: () => context
                              .read<QuotesBloc>()
                              .add(const DownloadActiveQuotePdfAction()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaperTotalRow extends StatelessWidget {
  const _PaperTotalRow({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.meta.copyWith(color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(
          amount,
          style: AppTextStyles.metaMedium.copyWith(
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
      ],
    );
  }
}
