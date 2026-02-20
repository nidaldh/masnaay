import 'package:stocktaking/const/common.dart';

const Map<String, String> ar = {
  'title': appTitle,
  // Add other translations
};

String translate(String key) {
  // Example function, implement based on your localization setup
  Map<String, String> translations = ar; // Assume Arabic for simplicity
  return translations[key] ?? key;
}