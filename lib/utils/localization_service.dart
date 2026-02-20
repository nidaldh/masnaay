import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LocalizationService {
  // Function to change the application language
  static void changeLanguage(
      BuildContext context, String languageCode, String countryCode) {
    context.setLocale(Locale(languageCode, countryCode));
  }

  // Get current locale
  static Locale getCurrentLocale(BuildContext context) {
    return context.locale;
  }

  // Check if the current language is RTL
  static bool isRTL(BuildContext context) {
    return context.locale.languageCode == 'ar';
  }
}

// // Extension on String for easier translation access
// extension TranslationExtension on String {
//   String get tr => this.tr();
// }
