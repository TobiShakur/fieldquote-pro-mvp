/// Base interface for typed domain errors across FieldQuote features.
abstract interface class FieldQuoteError implements Exception {
  String get dialogTitle;
  String get dialogText;
}
