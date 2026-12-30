final RegExp _pdfUnsafeChars = RegExp(
  r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F-\x9F\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
);

/// Sanitizes quote identifiers and client names for safe `.pdf` downloads.
String sanitizeQuotePdfFilename(String quoteNumber, String clientName) {
  final safeQuote = _sanitizeSegment(quoteNumber, fallback: 'Quote');
  final safeClient = _sanitizeSegment(clientName, fallback: 'Client');
  return 'FieldQuote_${safeQuote}_$safeClient.pdf';
}

/// Defensively sanitizes an arbitrary download filename and enforces `.pdf`.
String sanitizePdfDownloadFilename(String rawFileName) {
  final withoutExt = rawFileName.toLowerCase().endsWith('.pdf')
      ? rawFileName.substring(0, rawFileName.length - 4)
      : rawFileName;
  final safeStem = _sanitizeSegment(withoutExt, fallback: 'FieldQuote_Estimate');
  final capped = safeStem.length > 80 ? safeStem.substring(0, 80) : safeStem;
  return '$capped.pdf';
}

String _sanitizeSegment(String input, {required String fallback}) {
  final stripped = input
      .replaceAll(RegExp(r'[\x00-\x1F\x7F-\x9F/\\:*?"<>|]'), ' ')
      .replaceAll(RegExp(r'[^A-Za-z0-9\-_ ]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '_');
  if (stripped.isEmpty) return fallback;
  return stripped.length > 40 ? stripped.substring(0, 40) : stripped;
}

/// Strips C0/C1 controls, zero-width characters, and bidi overrides from PDF/share text.
String sanitizePdfText(String input) {
  return input
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(_pdfUnsafeChars, '')
      .trim();
}
