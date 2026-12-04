import 'package:intl/intl.dart';

/// Utilities for lossless integer-paise financial math and INR formatting.
///
/// All monetary values in the database and domain logic are stored as integer
/// paise (1 INR = 100 paise) to prevent floating-point rounding drift.
abstract final class MoneyUtils {
  static final NumberFormat _inrIntegerFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats integer [paise] as an INR currency string (e.g., `₹5,000` or `₹5,000.50`).
  static String formatPaise(int paise, {bool showZeroDecimals = false}) {
    final bool isNegative = paise < 0;
    final int absPaise = paise.abs();
    final int wholeRupees = absPaise ~/ 100;
    final int remainderPaise = absPaise % 100;

    final String formatted;
    if (remainderPaise == 0 && !showZeroDecimals) {
      formatted = _inrIntegerFormatter.format(wholeRupees);
    } else {
      formatted = _inrDecimalFormatter.format(absPaise / 100.0);
    }
    return isNegative ? '-$formatted' : formatted;
  }

  /// Parses a rupee string (e.g. `"5000"`, `"5,000.50"`, `"125.5"`) into integer paise
  /// without using floating-point multiplication.
  ///
  /// Returns `null` if the input is invalid or negative (unless [allowNegative] is true).
  static int? parseRupeesToPaise(String input, {bool allowNegative = false}) {
    final cleaned = input.trim().replaceAll(',', '').replaceAll('₹', '');
    if (cleaned.isEmpty) return null;

    final match = RegExp(r'^(-)?(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) return null;

    final isNegative = match.group(1) != null;
    if (isNegative && !allowNegative) return null;

    final rupees = int.tryParse(match.group(2)!);
    if (rupees == null) return null;

    final decimalPart = match.group(3) ?? '';
    final paddedPaise = decimalPart.padRight(2, '0');
    final paisePart = int.parse(paddedPaise);

    final total = rupees * 100 + paisePart;
    return isNegative ? -total : total;
  }
}
