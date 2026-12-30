import 'package:intl/intl.dart';

import 'domain_bounds.dart';

/// Deterministic USD currency and integer-cent rounding helpers.
abstract final class CurrencyFormatter {
  static final NumberFormat _usdCents = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 2,
  );

  static final NumberFormat _usdWhole = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 0,
  );

  static int toCents(double value) {
    if (!value.isFinite) return 0;
    final scaled = (value * 100).roundToDouble();
    if (!scaled.isFinite) return 0;
    return scaled
        .clamp(
          -DomainBounds.maxAccumulatedCents.toDouble(),
          DomainBounds.maxAccumulatedCents.toDouble(),
        )
        .toInt();
  }

  static double fromCents(int cents) => cents / 100.0;

  static double roundCents(double value) => fromCents(toCents(value));

  /// Fixed 2-decimal USD formatting (`$4,850.00`).
  static String formatUsd(double amount) {
    if (!amount.isFinite || amount == 0) return _usdCents.format(0.0);
    return _usdCents.format(amount);
  }

  /// Compact whole-dollar USD formatting for KPI strips (`$18,450`).
  static String formatUsdWhole(double amount) {
    if (!amount.isFinite) return _usdWhole.format(0);
    final bounded = amount.clamp(
      -DomainBounds.maxAccumulatedCents / 100.0,
      DomainBounds.maxAccumulatedCents / 100.0,
    );
    final rounded = bounded.round();
    return _usdWhole.format(rounded == 0 ? 0 : rounded);
  }

  /// Clean percentage formatting without trailing `.0` (`38%` or `8.25%`).
  static String formatPercent(double value, {int maxDecimals = 1}) {
    if (!value.isFinite) return '0%';
    final rounded = maxDecimals == 0
        ? value.round().toString()
        : value.toStringAsFixed(maxDecimals).replaceFirst(RegExp(r'\.?0+$'), '');
    return '${rounded == '-0' ? '0' : rounded}%';
  }

  /// Formats numeric quantity cleanly (`2` instead of `2.0`, `1.5` preserved).
  static String formatQuantity(double quantity) {
    if (!quantity.isFinite) return '0';
    final clamped = quantity.clamp(-DomainBounds.maxQuantity, DomainBounds.maxQuantity);
    if (clamped == clamped.roundToDouble()) {
      return clamped.toInt().toString();
    }
    return clamped.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
  }
}
