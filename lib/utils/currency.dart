import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CurrencyProvider extends ChangeNotifier {
  String _code = 'USD';

  CurrencyProvider();

  String get code => _code;
  String get symbol => _symbols[_code] ?? '\$';

  void setCurrency(String code) {
    if (code == _code) return;
    _code = code;
    notifyListeners();
  }

  String format(double amount, {String? fromCode}) {
    final locale = _locales[_code] ?? 'en_US';
    final symbol = _symbols[_code] ?? '';
    final double displayAmount =
        (fromCode != null && fromCode != _code)
            ? convert(amount, fromCode, _code)
            : amount;
    try {
      final f = NumberFormat.currency(locale: locale, symbol: symbol);
      return f.format(displayAmount);
    } catch (e) {
      return '$symbol${displayAmount.toStringAsFixed(2)}';
    }
  }

  static double convert(double amount, String fromCode, String toCode) {
    if (fromCode == toCode) return amount;
    final fromRate = _usdRates[fromCode] ?? 1.0;
    final toRate = _usdRates[toCode] ?? 1.0;
    final usdAmount = amount * fromRate;
    return usdAmount / toRate;
  }

  static const Map<String, double> _usdRates = {
    'USD': 1.0,
    'PHP': 0.018,
    'GBP': 1.22,
    'EUR': 1.08,
    'JPY': 0.0068,
    'SAR': 0.27,
    'CNY': 0.14,
    'INR': 0.012,
  };

  static const Map<String, String> _symbols = {
    'USD': '\$',
    'PHP': '₱',
    'GBP': '£',
    'EUR': '€',
    'JPY': '¥',
    'SAR': '﷼',
    'CNY': '¥',
    'INR': '₹'
  };

  static String symbolFor(String code) => _symbols[code] ?? '';

  static const Map<String, String> _locales = {
    'USD': 'en_US',
    'PHP': 'en_PH',
    'GBP': 'en_GB',
    'EUR': 'en_IE',
    'JPY': 'ja_JP',
    'SAR': 'ar_SA',
    'CNY': 'zh_CN',
    'INR': 'en_IN'
  };

  static List<String> get supportedCurrencies => _symbols.keys.toList();
}
