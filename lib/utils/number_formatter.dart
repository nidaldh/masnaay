import 'package:intl/intl.dart';

final numberFormatter =
    NumberFormat.currency(locale: 'ar', symbol: '₪', decimalDigits: 1);
final heNumberFormatter =
    NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 2);
final numberFormatterWithText =
    NumberFormat.currency(locale: 'en', symbol: '  شيكل', decimalDigits: 2);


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