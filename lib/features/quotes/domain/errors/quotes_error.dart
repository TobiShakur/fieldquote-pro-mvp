import '../../../../core/errors/fieldquote_error.dart';
import '../entities/quote_status.dart';

/// Typed errors emitted by quoting, margin validation, and PDF generation.
sealed class QuotesError implements FieldQuoteError {
  const QuotesError();
}

final class QuoteClientRequiredError extends QuotesError {
  const QuoteClientRequiredError();

  @override
  String get dialogTitle => 'Client required';

  @override
  String get dialogText => 'Select or add a client before saving this quote.';
}

final class QuoteTitleRequiredError extends QuotesError {
  const QuoteTitleRequiredError();

  @override
  String get dialogTitle => 'Project title required';

  @override
  String get dialogText => 'Enter a short scope title before saving this quote.';
}

final class QuoteEmptyItemsError extends QuotesError {
  const QuoteEmptyItemsError();

  @override
  String get dialogTitle => 'No line items added';

  @override
  String get dialogText =>
      'Add at least one labor, material, or equipment item before saving or generating a PDF.';
}

final class QuoteInvalidDiscountError extends QuotesError {
  const QuoteInvalidDiscountError();

  @override
  String get dialogTitle => 'Invalid discount';

  @override
  String get dialogText => 'Discount percentage must be between 0% and 100%.';
}

final class QuoteInvalidTaxError extends QuotesError {
  const QuoteInvalidTaxError();

  @override
  String get dialogTitle => 'Invalid tax rate';

  @override
  String get dialogText => 'Tax percentage must be between 0% and 50%.';
}

final class QuoteInvalidQuantityError extends QuotesError {
  const QuoteInvalidQuantityError();

  @override
  String get dialogTitle => 'Invalid quantity';

  @override
  String get dialogText =>
      'Every line item must have a finite quantity greater than 0 and up to 10,000.';
}

final class QuoteInvalidPriceError extends QuotesError {
  const QuoteInvalidPriceError();

  @override
  String get dialogTitle => 'Invalid amount';

  @override
  String get dialogText =>
      'Unit price and internal unit cost must be finite amounts between \$0.00 and \$10,000,000.00.';
}

final class QuoteLineItemLimitError extends QuotesError {
  const QuoteLineItemLimitError();

  @override
  String get dialogTitle => 'Line item limit reached';

  @override
  String get dialogText =>
      'A single estimate can contain up to 200 line items.';
}

final class QuoteInvalidTransitionError extends QuotesError {
  const QuoteInvalidTransitionError({
    required this.from,
    required this.to,
  });

  final QuoteStatus from;
  final QuoteStatus to;

  @override
  String get dialogTitle => 'Action not allowed';

  @override
  String get dialogText =>
      'Cannot move a ${from.label} quote to ${to.label}.';
}

final class QuoteAlreadyScheduledError extends QuotesError {
  const QuoteAlreadyScheduledError(this.quoteNumber);

  final String quoteNumber;

  @override
  String get dialogTitle => 'Job already scheduled';

  @override
  String get dialogText =>
      '$quoteNumber is already linked to a scheduled job on the timeline.';
}

final class QuoteNotFoundError extends QuotesError {
  const QuoteNotFoundError(this.quoteId);

  final String quoteId;

  @override
  String get dialogTitle => 'Quote not found';

  @override
  String get dialogText =>
      'This quote could not be found. Please refresh and try again.';
}

final class PdfGenerationError extends QuotesError {
  const PdfGenerationError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'PDF generation failed';

  @override
  String get dialogText =>
      'We could not build the PDF document for this quote. Please check line items and try again.';
}

final class PdfDownloadError extends QuotesError {
  const PdfDownloadError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'Download unavailable';

  @override
  String get dialogText =>
      'Direct PDF download is supported in web browsers. Your in-app preview remains available.';
}

final class QuotesUnexpectedError extends QuotesError {
  const QuotesUnexpectedError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'Quote error';

  @override
  String get dialogText =>
      'An unexpected error occurred while processing the quote.';
}
