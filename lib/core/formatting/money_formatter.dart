import 'package:intl/intl.dart';

/// Formatter for monetary values and currency
class MoneyFormatter {
  const MoneyFormatter._();

  static final Map<String, String> _currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'JPY': '¥',
    'CAD': 'CA\$',
    'AUD': 'AU\$',
  };

  static String getCurrencySymbol(String currencyCode) {
    return _currencySymbols[currencyCode.toUpperCase()] ?? currencyCode;
  }

  /// Formats a raw double or num to a standardized 2-decimal string
  static String format(double amount, {String currency = 'USD'}) {
    final symbol = getCurrencySymbol(currency);
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Formats signed amount with positive/negative indicator
  /// E.g. "+$50.00" or "-$24.50"
  static String formatSigned(
    double amount, {
    required String type, // 'income' | 'expense' | 'transfer'
    String currency = 'USD',
  }) {
    final formatted = format(amount, currency: currency);
    if (type == 'income') {
      return '+$formatted';
    } else if (type == 'expense') {
      return '-$formatted';
    }
    return formatted;
  }

  /// Parses canonical decimal amount safely from text input
  static double? parseAmount(String input) {
    final clean = input.trim().replaceAll(',', '');
    if (clean.isEmpty) return null;
    final val = double.tryParse(clean);
    if (val == null || val <= 0 || val.isNaN || val.isInfinite) {
      return null;
    }
    // Round to 2 decimal places to match NUMERIC(14,2)
    return double.parse(val.toStringAsFixed(2));
  }
}

