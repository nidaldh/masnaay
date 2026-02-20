import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';

class MultiFileAssetLoader extends AssetLoader {
  MultiFileAssetLoader();

  // Define all the domain files for the stocktaking app
  final files = [
    'common',
    'auth',
    'dashboard',
    'products',
    'sales',
    'purchases',
    'expenses',
    'reports',
    'contacts',
    'vendors',
    'reservations',
    'returns',
    'checks',
    'cash',
    'payments',
    'orders',
    'transactions',
    'permissions',
    'operations',
    'validation',
    'errors',
    'visits',
    'store_status'
  ];

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final result = <String, dynamic>{};

    for (final file in files) {
      try {
        final jsonString = await rootBundle.loadString(
            'assets/translations/${locale.languageCode}/$file.json');
        result.addAll(Map<String, dynamic>.from(json.decode(jsonString)));
      } catch (e) {
        // Log the error or handle it as needed
        print(
            'Error loading translation file: ${locale.languageCode}/$file.json');
        print(e);
      }
    }
    return result;
  }
}
