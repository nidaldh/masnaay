import 'package:intl/intl.dart';

final numberFormatter =
    NumberFormat.currency(locale: 'ar', symbol: '₪', decimalDigits: 1);
final heNumberFormatter =
    NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 2);
final numberFormatterWithText =
    NumberFormat.currency(locale: 'en', symbol: '  شيكل', decimalDigits: 2);
