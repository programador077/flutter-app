import 'package:intl/intl.dart';
import '../models/currency.dart';

class CurrencyFormatter {
  static String format(double amount, Currency currency, {bool showCode = false}) {
    // Create number formatter with locale
    final formatter = NumberFormat.currency(
      locale: currency.locale,
      symbol: currency.symbol,
      decimalDigits: 2,
    );
    
    final formatted = formatter.format(amount);
    
    // Add currency code if requested
    if (showCode) {
      return '$formatted ${currency.code}';
    }
    
    return formatted;
  }

  static String formatCompact(double amount, Currency currency) {
    final formatter = NumberFormat.compactCurrency(
      locale: currency.locale,
      symbol: currency.symbol,
      decimalDigits: 1,
    );
    
    return formatter.format(amount);
  }
}
