import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/filename_sanitizer.dart';
import '../../../catalog/domain/entities/business_profile_entity.dart';
import '../../../clients/domain/entities/client_entity.dart';
import '../entities/quote_entity.dart';
import '../errors/quotes_error.dart';

/// Builds a customer-safe plain-text summary suitable for WhatsApp or email.
///
/// Strictly omits internal unit cost, total cost, gross profit, and margin %.
final class FormatQuoteShareSummaryUseCase {
  const FormatQuoteShareSummaryUseCase();

  String call({
    required QuoteEntity quote,
    required ClientEntity client,
    required BusinessProfileEntity profile,
  }) {
    if (quote.items.isEmpty) {
      throw const QuoteEmptyItemsError();
    }

    final site = quote.siteAddress.isEmpty
        ? client.propertyAddress
        : quote.siteAddress;
    final buffer = StringBuffer()
      ..writeln(
        '${sanitizePdfText(profile.companyName)} (Lic: ${sanitizePdfText(profile.licenseNumber)})',
      )
      ..writeln(
        'Quote ${sanitizePdfText(quote.quoteNumber)} - ${sanitizePdfText(quote.title)}',
      )
      ..writeln('Prepared for: ${sanitizePdfText(client.name)}')
      ..writeln('Site: ${sanitizePdfText(site)}')
      ..writeln()
      ..writeln('Items:');

    for (final item in quote.items) {
      final qty = CurrencyFormatter.formatQuantity(item.quantity);
      final lineTotal = CurrencyFormatter.formatUsd(item.lineTotal);
      buffer.writeln(
        '- [${item.category.label}] ${sanitizePdfText(item.description)} ($qty ${sanitizePdfText(item.unit)}) - $lineTotal',
      );
    }

    buffer
      ..writeln()
      ..writeln('Subtotal: ${CurrencyFormatter.formatUsd(quote.totals.subtotal)}');

    if (quote.discountPercent > 0) {
      final pct = CurrencyFormatter.formatPercent(
        quote.discountPercent,
        maxDecimals: 2,
      );
      buffer.writeln(
        'Discount ($pct): -${CurrencyFormatter.formatUsd(quote.totals.discountAmount)}',
      );
    }

    final taxPct = CurrencyFormatter.formatPercent(
      quote.taxPercent,
      maxDecimals: 2,
    );
    buffer
      ..writeln(
        'Tax ($taxPct): ${CurrencyFormatter.formatUsd(quote.totals.taxAmount)}',
      )
      ..writeln('Total: ${CurrencyFormatter.formatUsd(quote.totals.grandTotal)}')
      ..writeln()
      ..writeln(
        'Valid until: ${DateFormatter.formatFullDate(quote.validUntilDate)}',
      )
      ..write('Terms: ${sanitizePdfText(profile.paymentTerms)}');

    return buffer.toString();
  }
}
