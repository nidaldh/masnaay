import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/token_manager.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/user_model.dart';

class UserManager {
  static const String _userKey = 'user';
  static const String _storeKey = 'store';

  static UserModel? _cachedUser;
  static StoreModel? _cachedStore;
  static bool _isInitialized = false;

  // Call this at app startup (in splash screen)
  static Future<void> initialize() async {
    _cachedUser = await userInfo(forceRefresh: true);
    _cachedStore = await getStore(forceRefresh: true);
    _isInitialized = true;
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

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_storeKey);
    _cachedUser = null;
    _cachedStore = null;
  }

  static Future<UserModel?> userInfo({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedUser != null) return _cachedUser;
    try {
      if ((await TokenManager.getToken()) == null) {
        return null;
      }

      final infoResponse = await ApiClient.get('/api/auth/user-store-info');
      // Handle 401 authentication failure silently (already handled by interceptor)
      if (infoResponse.statusCode == 401) {
        return null;
      }
      if (infoResponse.statusCode == 200) {
        final data = SuccessResponseModel.fromJson(infoResponse.data);
        await saveUser(data.user);
        await saveStore(data.store);
        _cachedUser = data.user;
        return data.user;
      }
    } catch (e, s) {
      // Check if error is 401 DioException - handle silently (auth failure already handled)
      if (e is DioException && e.response?.statusCode == 401) {
        return null;
      }
      ApiClient.logError(e, s);
    }
    return null;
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
