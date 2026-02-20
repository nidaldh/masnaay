import 'package:mahaly/utils/api_client.dart';

class ProductAttributeOptionsService {
  static final ProductAttributeOptionsService _instance = ProductAttributeOptionsService._internal();

  factory ProductAttributeOptionsService() => _instance;

  ProductAttributeOptionsService._internal();

  final String baseUrl = '/api/v1/product-attributes';

  // Cache for options to reduce API calls
  final Map<String, List<String>> _optionsCache = {};
  DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  /// Get all options for all attributes for the current store
  Future<Map<String, List<String>>> getAllOptions({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCacheValid() && _optionsCache.isNotEmpty) {
      return Map.from(_optionsCache);
    }

    try {
      final response = await ApiClient.get('$baseUrl/options');
      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final options = data.map((key, value) => MapEntry(key, List<String>.from(value)));

        // Update cache
        _optionsCache.clear();
        _optionsCache.addAll(options);
        _lastFetchTime = DateTime.now();

        return options;
      } else {
        throw Exception('Failed to fetch options: ${response.statusCode}');
      }
    } catch (e) {
      // Return cached data if available, otherwise rethrow
      if (_optionsCache.isNotEmpty) {
        return Map.from(_optionsCache);
      }
      throw Exception('Failed to fetch attribute options: $e');
    }
  }

  /// Get options for a specific attribute
  Future<List<String>> getOptionsForAttribute(String attributeKey, {bool forceRefresh = false}) async {
    // First try to get from all options cache
    if (!forceRefresh && _isCacheValid() && _optionsCache.containsKey(attributeKey)) {
      return List.from(_optionsCache[attributeKey]!);
    }

    try {
      final response = await ApiClient.get('$baseUrl/$attributeKey/options');
      if (response.statusCode == 200) {
        final data = response.data['data'];
        final options = List<String>.from(data['options']);

        // Update cache
        _optionsCache[attributeKey] = options;
        _lastFetchTime = DateTime.now();

        return options;
      } else {
        throw Exception('Failed to fetch options for attribute: ${response.statusCode}');
      }
    } catch (e) {
      // Return cached data if available, otherwise empty list
      if (_optionsCache.containsKey(attributeKey)) {
        return List.from(_optionsCache[attributeKey]!);
      }
      throw Exception('Failed to fetch options for attribute $attributeKey: $e');
    }
  }

  /// Add a new option value for an attribute
  Future<String> addOption(String attributeKey, String optionValue) async {
    try {
      final response = await ApiClient.post(
        '$baseUrl/$attributeKey/options',
        {'option_value': optionValue}
      );

      if (response.statusCode == 201) {
        // Invalidate cache to force refresh on next fetch
        _invalidateCache();

        return optionValue;
      } else {
        throw Exception('Failed to add option: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to add option: $e');
    }
  }

  /// Remove an option value for an attribute
  Future<void> removeOption(String attributeKey, String optionValue) async {
    try {
      final encodedValue = Uri.encodeComponent(optionValue);
      final response = await ApiClient.delete('$baseUrl/$attributeKey/options/$encodedValue');

      if (response.statusCode == 200) {
        // Invalidate cache to force refresh on next fetch
        _invalidateCache();
      } else {
        throw Exception('Failed to remove option: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove option: $e');
    }
  }

  /// Refresh all options cache
  Future<Map<String, List<String>>> refreshOptions() async {
    return await getAllOptions(forceRefresh: true);
  }

  /// Check if cache is still valid
  bool _isCacheValid() {
    if (_lastFetchTime == null) return false;
    return DateTime.now().difference(_lastFetchTime!) < _cacheDuration;
  }

  /// Invalidate the cache
  void _invalidateCache() {
    _optionsCache.clear();
    _lastFetchTime = null;
  }

  /// Clear cache manually (useful for logout, etc.)
  void clearCache() {
    _invalidateCache();
  }

  /// Get cached options for an attribute (without API call)
  List<String>? getCachedOptionsForAttribute(String attributeKey) {
    if (_isCacheValid() && _optionsCache.containsKey(attributeKey)) {
      return List.from(_optionsCache[attributeKey]!);
    }
    return null;
  }

  /// Check if attribute has cached options
  bool hasCachedOptions(String attributeKey) {
    return _isCacheValid() && _optionsCache.containsKey(attributeKey);
  }
}