import 'package:intl/intl.dart';

/// Utility class for currency formatting and display
/// Centralizes currency formatting to ensure consistency across the app
class CurrencyUtils {
  static const String _currencySymbol = '₹';
  static const int _decimalDigits = 2;
  
  /// Format amount with rupee symbol
  static String formatAmount(double amount) {
    return NumberFormat.currency(
      symbol: _currencySymbol,
      decimalDigits: _decimalDigits,
    ).format(amount);
  }
  
  /// Format amount with rupee symbol (no decimals)
  static String formatAmountNoDecimals(double amount) {
    return NumberFormat.currency(
      symbol: _currencySymbol,
      decimalDigits: 0,
    ).format(amount);
  }
  
  /// Format amount with rupee symbol (compact format)
  static String formatAmountCompact(double amount) {
    if (amount >= 10000000) {
      return '${_currencySymbol}${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '${_currencySymbol}${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${_currencySymbol}${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return formatAmount(amount);
    }
  }
  
  /// Get currency symbol
  static String get currencySymbol => _currencySymbol;
  
  /// Parse amount from string (removes currency symbol)
  static double parseAmount(String amountString) {
    final cleanString = amountString.replaceAll(_currencySymbol, '').replaceAll(',', '');
    return double.tryParse(cleanString) ?? 0.0;
  }
}
