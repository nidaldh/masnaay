import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported application currencies
enum AppCurrency { nis, usd, jod }

/// Maps currency to its symbol and decimal digits
class _CurrencySpec {
  final String symbol;
  final int decimalDigits;

  const _CurrencySpec({required this.symbol, required this.decimalDigits});
}

const Map<AppCurrency, _CurrencySpec> _currencySpecs = {
  AppCurrency.nis: _CurrencySpec(symbol: ' شيكل ', decimalDigits: 2),
  AppCurrency.usd: _CurrencySpec(symbol: ' \$ ', decimalDigits: 2),
  AppCurrency.jod: _CurrencySpec(symbol: ' د.أ ', decimalDigits: 2),
};

/// Manages active currency and provides a formatter for it
class CurrencyManager {
  static const String _prefsKey = 'active_currency';

  static AppCurrency _activeCurrency = AppCurrency.nis;
  static NumberFormat _activeFormatter = NumberFormat.currency(
      locale: 'en',
      symbol: _currencySpecs[_activeCurrency]!.symbol,
      decimalDigits: _currencySpecs[_activeCurrency]!.decimalDigits);
  static final ValueNotifier<AppCurrency> _currencyNotifier =
      ValueNotifier<AppCurrency>(_activeCurrency);

  /// Call once during app startup to restore saved currency
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved != null) {
        final restored = AppCurrency.values
            .firstWhere((e) => e.name == saved, orElse: () => _activeCurrency);
        _setCurrency(restored, persist: false);
      }
    } catch (_) {
      // Ignore persistence errors; default remains NIS
    }
  }

  static AppCurrency get activeCurrency => _activeCurrency;
  static ValueListenable<AppCurrency> get currencyListenable =>
      _currencyNotifier;

  /// Set active currency; persists choice
  static Future<void> setCurrency(AppCurrency currency) async {
    _setCurrency(currency, persist: true);
  }

  static void _setCurrency(AppCurrency currency,
      {required bool persist}) async {
    _activeCurrency = currency;
    final spec = _currencySpecs[currency]!;
    _activeFormatter = NumberFormat.currency(
        locale: 'en', symbol: spec.symbol, decimalDigits: spec.decimalDigits);
    if (_currencyNotifier.value != _activeCurrency) {
      _currencyNotifier.value = _activeCurrency;
    }
    if (persist) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefsKey, currency.name);
      } catch (_) {
        // Ignore persistence errors
      }
    }
  }

  /// Returns the current NumberFormat for the active currency
  static NumberFormat get formatter => _activeFormatter;
}

/// Backward-compatible global formatter accessor.
/// Existing code can continue calling numberFormatter.format(x)
final numberFormatter = _FormatterProxy();

/// Formatter proxy that delegates to CurrencyManager.formatter
class _FormatterProxy {
  String format(num value) => CurrencyManager.formatter.format(value);
}

/// Symbol-less formatter for numeric alignment or statements
final heNumberFormatter =
    NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 2);

/// Custom text after the number, e.g., "123.00 شيكل"
final numberFormatterWithText = NumberFormat.currency(
  locale: 'en',
  symbol: 'شيكل',
  decimalDigits: 2,
  customPattern: '#,##0.00 ¤',
);

extension NumExt on num {
  String toFixed(int fractionDigits) {
    return toStringAsFixed(fractionDigits);
  }

  static num fromString(dynamic value) {
    if (value == null) {
      return 0;
    }
    return num.tryParse(value.toString()) ?? 0;
  }
}
