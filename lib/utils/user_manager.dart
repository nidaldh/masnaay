import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/token_manager.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/user_model.dart';

class UserManager {
  static const String _userKey = 'user';
  static const String _storeKey = 'store';
  static const String _productAttributesKey = 'product_attributes';

  static UserModel? _cachedUser;
  static StoreModel? _cachedStore;
  static List<ProductAttribute>? _cachedProductAttributes;
  static bool _isInitialized = false;

  // Call this at app startup (in splash screen)
  static Future<void> initialize() async {
    try {
      _cachedUser = await userInfo(forceRefresh: true);
      _cachedStore = await getStore(forceRefresh: true);

      // Fetch product attributes on app boot
      if (_cachedStore != null) {
        try {
          await getProductAttributes(forceRefresh: true);
        } catch (e) {
          // Continue even if product attributes fail
          ApiClient.logError(e, null);
        }
      }
    } catch (e) {
      // Continue initialization even if API calls fail
      // Try to load from cache
      try {
        final prefs = await SharedPreferences.getInstance();
        final userData = prefs.getString(_userKey);
        if (userData != null) {
          _cachedUser = UserModel.fromJson(jsonDecode(userData));
        }
        final storeData = prefs.getString(_storeKey);
        if (storeData != null) {
          _cachedStore = StoreModel.fromJson(jsonDecode(storeData));
        }
      } catch (_) {
        // Cache loading failed, continue with null values
      }
      ApiClient.logError(e, null);
    } finally {
      _isInitialized = true; // Always mark as initialized
    }
  }

  static Future<void> saveUser(UserModel newUser) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(newUser.toJson()));
    _cachedUser = newUser;
  }

  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      _cachedUser = UserModel.fromJson(jsonDecode(userData));
      return user;
    }
    return null;
  }

  static Future<void> saveStore(StoreModel? newStore) async {
    final prefs = await SharedPreferences.getInstance();
    if (newStore != null) {
      await prefs.setString(_storeKey, jsonEncode(newStore.toJson()));
    } else {
      await prefs.remove(_storeKey);
    }
    _cachedStore = newStore;
  }

  static Future<StoreModel?> getStore({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedStore != null) return _cachedStore;
    final prefs = await SharedPreferences.getInstance();
    final storeData = prefs.getString(_storeKey);
    if (storeData != null) {
      _cachedStore = StoreModel.fromJson(jsonDecode(storeData));
      _cachedStore = store;
      return store;
    }
    return null;
  }

  static Future<void> saveProductAttributes(
      List<ProductAttribute>? attributes) async {
    final prefs = await SharedPreferences.getInstance();
    if (attributes != null && attributes.isNotEmpty) {
      final jsonList = attributes.map((e) => e.toJson()).toList();
      await prefs.setString(_productAttributesKey, jsonEncode(jsonList));
    } else {
      await prefs.remove(_productAttributesKey);
    }
    _cachedProductAttributes = attributes;
  }

  static Future<List<ProductAttribute>?> getProductAttributes(
      {bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedProductAttributes != null) {
      return _cachedProductAttributes;
    }

    // Load from SharedPreferences first
    final prefs = await SharedPreferences.getInstance();
    final attributesData = prefs.getString(_productAttributesKey);

    if (attributesData == null) {
      // Try to migrate from old store data (backward compatibility)
      final storeData = prefs.getString(_storeKey);
      if (storeData != null) {
        try {
          final storeJson = jsonDecode(storeData);
          if (storeJson['product_attributes'] != null) {
            final oldAttributes = storeJson['product_attributes'];
            if (oldAttributes is List) {
              final migrated = oldAttributes
                  .map((e) =>
                      ProductAttribute.fromJson(e as Map<String, dynamic>))
                  .toList();
              await saveProductAttributes(migrated);
              return migrated;
            }
          }
        } catch (_) {
          // Migration failed, continue
        }
      }
    }

    // Try to fetch from API if forceRefresh or cache is empty
    if (forceRefresh || _cachedProductAttributes == null) {
      try {
        if (store != null && (await TokenManager.getToken()) != null) {
          final response = await ApiClient.get(
              '/api/stores/${store!.id}/product-attributes');
          if (response.statusCode == 200 && response.data['success'] == true) {
            final attributesJson = response.data['data'] as List<dynamic>;
            final fetchedAttributes = attributesJson
                .map(
                    (e) => ProductAttribute.fromJson(e as Map<String, dynamic>))
                .toList();
            await saveProductAttributes(fetchedAttributes);
            return fetchedAttributes;
          }
        }
      } catch (e) {
        // If API fetch fails, try to load from SharedPreferences
        ApiClient.logError(e, null);
      }
    }

    // Load from SharedPreferences as fallback (if not already loaded)
    if (_cachedProductAttributes == null && attributesData != null) {
      try {
        final decoded = jsonDecode(attributesData) as List<dynamic>;
        _cachedProductAttributes = decoded
            .map((e) => ProductAttribute.fromJson(e as Map<String, dynamic>))
            .toList();
        return _cachedProductAttributes;
      } catch (_) {
        return null;
      }
    }

    return _cachedProductAttributes;
  }

  static List<ProductAttribute> getFilterableAttributes() {
    final attributes = _cachedProductAttributes ?? [];
    return attributes.where((e) => e.isFilterable).toList();
  }

  static List<ProductAttribute> getMobileAttributes() {
    final attributes = _cachedProductAttributes ?? [];
    return attributes.where((e) => e.showInMobile).toList();
  }

  static List<ProductAttribute> getTableAttributes() {
    final attributes = _cachedProductAttributes ?? [];
    return attributes.where((e) => e.showInTable).toList();
  }

  static List<ProductAttribute> getInvoiceAttributes() {
    final attributes = _cachedProductAttributes ?? [];
    return attributes.where((e) => e.showInInvoice).toList();
  }

  static List<ProductAttribute>? get cachedProductAttributes =>
      _cachedProductAttributes;

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_storeKey);
    await prefs.remove(_productAttributesKey);
    _cachedUser = null;
    _cachedStore = null;
    _cachedProductAttributes = null;
  }

  static Future<UserModel?> userInfo({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedUser != null) return _cachedUser;
    
    // Try to load from cache first
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    UserModel? cachedUser;
    if (userData != null) {
      try {
        cachedUser = UserModel.fromJson(jsonDecode(userData));
      } catch (_) {
        // Invalid cached data, continue
      }
    }
    
    try {
      if ((await TokenManager.getToken()) == null) {
        return cachedUser; // Return cached user if exists, null otherwise
      }

      final infoResponse = await ApiClient.get('/api/auth/user-store-info');
      
      // Handle 401 authentication failure - clear cache and return null
      if (infoResponse.statusCode == 401) {
        await clear();
        return null;
      }
      
      if (infoResponse.statusCode == 200) {
        final data = SuccessResponseModel.fromJson(infoResponse.data);
        await saveUser(data.user);
        await saveStore(data.store);
        _cachedUser = data.user;
        return data.user;
      }
      
      // Non-200, non-401 response - return cached user if available
      return cachedUser;
    } catch (e, s) {
      // Check if error is 401 DioException - clear cache and return null
      if (e is DioException && e.response?.statusCode == 401) {
        await clear();
        return null;
      }
      
      // For other errors (network, 500, etc.), return cached user if available
      ApiClient.logError(e, s);
      return cachedUser; // Return cached user instead of null
    }
  }

  // Call these when logging out or changing user/store
  static void clearUserCache() {
    _cachedUser = null;
  }

  static void clearStoreCache() {
    _cachedStore = null;
  }

  // Synchronous getters that use cached values
  static UserModel? get user => _cachedUser;

  static StoreModel? get store => _cachedStore;

  static bool get isInitialized => _isInitialized;
}
