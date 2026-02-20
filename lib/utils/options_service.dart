import 'package:mahaly/services/product_attribute_options_service.dart';

class OptionsService {
  static final OptionsService _instance = OptionsService._internal();

  factory OptionsService() => _instance;

  OptionsService._internal();

  final ProductAttributeOptionsService _apiService = ProductAttributeOptionsService();

  // Keep a local cache for backward compatibility and performance
  final Map<String, List<String>> _attributeOptions = {};

  /// Initialize options by fetching from API
  Future<void> initializeOptions() async {
    try {
      final allOptions = await _apiService.getAllOptions();
      _attributeOptions.clear();
      _attributeOptions.addAll(allOptions);
    } catch (e) {
      // If API fails, keep existing cache or leave empty
      // This allows offline operation with cached data
    }
  }

  /// Refresh options from API
  Future<void> refreshOptions() async {
    await initializeOptions();
  }

  /// Get options for a specific attribute
  Future<List<String>> getOptionsForAttribute(String attributeName,
      {bool includeEmpty = false, bool forceRefresh = false}) async {

    // Try to get from cache first
    if (!forceRefresh && _attributeOptions.containsKey(attributeName)) {
      return _attributeOptions[attributeName]! + (includeEmpty ? ['-'] : []);
    }

    // Fetch from API
    try {
      final options = await _apiService.getOptionsForAttribute(attributeName, forceRefresh: forceRefresh);

      // Update cache
      _attributeOptions[attributeName] = options;

      return options + (includeEmpty ? ['-'] : []);
    } catch (e) {
      // Return cached data if available, otherwise empty list
      if (_attributeOptions.containsKey(attributeName)) {
        return _attributeOptions[attributeName]! + (includeEmpty ? ['-'] : []);
      }
      return includeEmpty ? ['-'] : [];
    }
  }

  /// Add a new option for an attribute (both to API and cache)
  Future<void> addOptionForAttribute(String attributeName, String newOption) async {
    try {
      // Add to API first
      await _apiService.addOption(attributeName, newOption);

      // Update local cache
      if (!_attributeOptions.containsKey(attributeName)) {
        _attributeOptions[attributeName] = [];
      }
      if (!_attributeOptions[attributeName]!.contains(newOption)) {
        _attributeOptions[attributeName]!.add(newOption);
      }
    } catch (e) {
      // If API fails, still update local cache for offline operation
      if (!_attributeOptions.containsKey(attributeName)) {
        _attributeOptions[attributeName] = [];
      }
      if (!_attributeOptions[attributeName]!.contains(newOption)) {
        _attributeOptions[attributeName]!.add(newOption);
      }
      rethrow;
    }
  }

  /// Remove an option for an attribute (both from API and cache)
  Future<void> removeOptionForAttribute(String attributeName, String option) async {
    try {
      // Remove from API first
      await _apiService.removeOption(attributeName, option);

      // Update local cache
      if (_attributeOptions.containsKey(attributeName)) {
        _attributeOptions[attributeName]!.remove(option);
      }
    } catch (e) {
      // If API fails, still update local cache
      if (_attributeOptions.containsKey(attributeName)) {
        _attributeOptions[attributeName]!.remove(option);
      }
      rethrow;
    }
  }

  /// Get options synchronously (from cache only)
  List<String> getOptionsForAttributeSync(String attributeName,
      {bool includeEmpty = false}) {
    return (_attributeOptions[attributeName] ?? []) +
        (includeEmpty ? ['-'] : []);
  }

  /// Check if attribute has cached options
  bool hasCachedOptions(String attributeName) {
    return _attributeOptions.containsKey(attributeName) &&
           _attributeOptions[attributeName]!.isNotEmpty;
  }

  /// Clear local cache
  void clearCache() {
    _attributeOptions.clear();
    _apiService.clearCache();
  }

  /// Get all cached options
  Map<String, List<String>> getAllCachedOptions() {
    return Map.from(_attributeOptions);
  }
}
