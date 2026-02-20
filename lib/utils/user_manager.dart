import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/token_manager.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/models/user_model.dart';

class UserManager {
  static const String _userKey = 'user';
  static const String _storeKey = 'store';
  static StoreModel? store;
  static UserModel? user;

  static Future<void> saveUser(UserModel newUser) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(newUser.toJson()));
    user = newUser;
  }

  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      user = UserModel.fromJson(jsonDecode(userData));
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
    store = newStore;
  }

  static Future<StoreModel?> getStore() async {
    final prefs = await SharedPreferences.getInstance();
    final storeData = prefs.getString(_storeKey);
    if (storeData != null) {
      store = StoreModel.fromJson(jsonDecode(storeData));
      return store;
    }
    return null;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_storeKey);
  }

  static Future<UserModel?> userInfo() async {
    try {
      if((await TokenManager.getToken()) == null) {
        return null;
      }

      final infoResponse = await ApiClient.get(
        '/api/auth/user-store-info',
        isAuth: true,
      );
      if (infoResponse.statusCode == 200) {
        final data = SuccessResponseModel.fromJson(infoResponse.data);
        await saveUser(data.user);
        await saveStore(data.store);
        return data.user;
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    }
    return null;
  }
}
