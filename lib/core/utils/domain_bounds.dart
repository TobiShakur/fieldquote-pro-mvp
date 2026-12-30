/// Shared pure-Dart numeric, text-length, and DTO parsing bounds.
abstract final class DomainBounds {
  static const double maxQuantity = 10000.0;
  static const double maxStepperQuantity = 999.0;
  static const double maxUnitAmount = 10000000.0;
  static const int maxAccumulatedCents = 9000000000000;
  static const int maxLineItems = 200;
  static const int maxChecklistItems = 50;
  static const int minDurationMinutes = 15;
  static const int maxDurationMinutes = 1440;
  static const int maxShortTextLength = 120;
  static const int maxLongTextLength = 2000;
  static const int maxEmailLength = 254;
  static const int maxUnitLength = 24;
  static const int maxSkuLength = 40;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _controlChars = RegExp(r'[\x00-\x1F\x7F]');

  /// Returns `true` when [raw] is a finite number inside `[min, max]`.
  static bool isFiniteInRange(double raw, {required double min, required double max}) =>
      raw.isFinite && raw >= min && raw <= max;

  /// Parses an arbitrary DTO value into a finite double clamped to `[min, max]`.
  static double safeFiniteDouble(
    Object? raw, {
    required double fallback,
    double min = 0.0,
    double max = maxUnitAmount,
  }) {
    final parsed = switch (raw) {
      final num value => value.toDouble(),
      final String text => double.tryParse(text.trim()),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite) return fallback;
    return parsed.clamp(min, max).toDouble();
  }

  /// Parses an arbitrary DTO value into a finite int clamped to `[min, max]`.
  static int safeClampedInt(
    Object? raw, {
    required int fallback,
    required int min,
    required int max,
  }) {
    final parsed = switch (raw) {
      final int value => value,
      final num value when value.isFinite => value.toInt(),
      final String text => int.tryParse(text.trim()),
      _ => null,
    };
    if (parsed == null) return fallback;
    return parsed.clamp(min, max);
  }

  /// Extracts a String defensively and trims excess length.
  static String safeString(
    Object? raw, {
    String fallback = '',
    int maxLength = maxLongTextLength,
  }) {
    if (raw is! String) return fallback;
    return raw.length > maxLength ? raw.substring(0, maxLength) : raw;
  }

  /// RFC 5321 length & control-char safe email check.
  static bool isValidEmail(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > maxEmailLength) return false;
    if (_controlChars.hasMatch(trimmed)) return false;
    return _emailPattern.hasMatch(trimmed);
  }

  /// Shared gross margin formula `(sell - cost) / sell * 100`, rounded to 0.1%.
  static double computeGrossMarginPercent({
    required double sell,
    required double cost,
  }) {
    if (!sell.isFinite || !cost.isFinite || sell <= 0) return 0.0;
    final ratio = ((sell - cost) / sell) * 1000;
    if (!ratio.isFinite) return 0.0;
    return (ratio.round() / 10.0).clamp(-999.9, 100.0).toDouble();
  }
}
