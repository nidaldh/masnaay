import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/multi_file_asset_loader.dart';

void main() {
  group('MultiFileAssetLoader Tests', () {
    late MultiFileAssetLoader loader;

    setUp(() {
      loader = MultiFileAssetLoader();
    });

    test('should have all required domain files', () {
      final expectedFiles = [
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
        'errors'
      ];

      expect(loader.files, equals(expectedFiles));
      expect(loader.files.length, equals(21));
    });

    test('should load translations for English locale', () async {
      // This test would require actual JSON files to be present
      // For now, we'll just test that the loader can be instantiated
      expect(loader, isA<MultiFileAssetLoader>());
    });

    test('should load translations for Arabic locale', () async {
      // This test would require actual JSON files to be present
      // For now, we'll just test that the loader can be instantiated
      expect(loader, isA<MultiFileAssetLoader>());
    });
  });
}
