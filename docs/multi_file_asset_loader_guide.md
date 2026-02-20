# Multi-File Asset Loader Guide

## Overview

The `MultiFileAssetLoader` is a custom asset loader for EasyLocalization that loads translations from multiple domain-based JSON files instead of a single monolithic file.

## How It Works

The loader automatically loads all translation files from the domain-based structure:

```
assets/translations/
├── ar/
│   ├── common.json
│   ├── auth.json
│   ├── dashboard.json
│   └── ... (other domain files)
└── en/
    ├── common.json
    ├── auth.json
    ├── dashboard.json
    └── ... (other domain files)
```

## Implementation

### 1. MultiFileAssetLoader Class

```dart
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';

class MultiFileAssetLoader extends AssetLoader {
  MultiFileAssetLoader();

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
    'errors'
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
        print('Error loading translation file: ${locale.languageCode}/$file.json');
        print(e);
      }
    }
    return result;
  }
}
```

### 2. Integration in main.dart

```dart
import 'package:mahaly/utils/multi_file_asset_loader.dart';

// In your main() function:
runApp(
  EasyLocalization(
    supportedLocales: const [
      Locale('ar', 'SA'),
      Locale('en', 'US'),
    ],
    path: 'assets/translations',
    startLocale: const Locale('ar', 'SA'),
    fallbackLocale: const Locale('ar', 'SA'),
    assetLoader: MultiFileAssetLoader(), // Add this line
    child: MultiProvider(
      providers: providers,
      child: const MyApp(),
    ),
  ),
);
```

## Benefits

1. **Modular Organization**: Translations are organized by domain/feature
2. **Easier Maintenance**: Developers can work on specific domains without conflicts
3. **Better Performance**: Only loads required translation files
4. **Scalability**: Easy to add new domains without affecting existing ones
5. **Error Handling**: Gracefully handles missing files with error logging

## Error Handling

The loader includes error handling for missing files:

- If a domain file is missing, it logs an error and continues loading other files
- The app continues to function with available translations
- Missing translations will show the key name instead of the translated text

## Adding New Domains

To add a new domain:

1. **Create the translation files**:

   ```
   assets/translations/en/new_domain.json
   assets/translations/ar/new_domain.json
   ```

2. **Add to the files list** in `MultiFileAssetLoader`:

   ```dart
   final files = [
     'common',
     'auth',
     // ... existing files
     'new_domain', // Add your new domain
   ];
   ```

3. **Test the new domain** to ensure translations load correctly

## Testing

Run the tests to verify the loader works correctly:

```bash
flutter test test/multi_file_asset_loader_test.dart
```

## Troubleshooting

### Common Issues

1. **Missing translation files**: Check that all domain files exist in both `ar/` and `en/` directories
2. **JSON syntax errors**: Validate JSON files for proper syntax
3. **Asset path issues**: Ensure the path in `pubspec.yaml` includes the translation directories

### Debug Mode

Enable debug logging to see which files are being loaded:

```dart
// The loader automatically logs errors when files are missing
// Check the console output for any loading errors
```

## Migration from Single File

If migrating from a single translation file:

1. **Backup your current translations**
2. **Organize translations into domain files**
3. **Update the asset loader**
4. **Test thoroughly**
5. **Remove old single file after verification**

## Best Practices

1. **Keep domain files focused**: Each file should contain only related translations
2. **Use consistent naming**: Follow the established naming convention
3. **Test regularly**: Verify translations work after any changes
4. **Document changes**: Update this guide when adding new domains
5. **Version control**: Commit translation changes with clear messages
