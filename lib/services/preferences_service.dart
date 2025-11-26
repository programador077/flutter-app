import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency.dart';

class PreferencesService {
  static final PreferencesService instance = PreferencesService._init();
  static const _currencyCodeKey = 'selected_currency_code';
  
  PreferencesService._init();

  // Get selected currency
  Future<Currency> getSelectedCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_currencyCodeKey);
      
      if (code == null) {
        // Default to ARS (Peso Argentino)
        return Currencies.ars;
      }
      
      return Currencies.fromCode(code);
    } catch (e) {
      // If SharedPreferences fails (e.g., in web), return default
      print('Error loading currency preference: $e');
      return Currencies.ars;
    }
  }

  // Set selected currency
  Future<void> setSelectedCurrency(Currency currency) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currencyCodeKey, currency.code);
    } catch (e) {
      print('Error saving currency preference: $e');
    }
  }

  // Clear all preferences
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
