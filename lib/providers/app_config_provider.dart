import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mahaly/models/response/app_update_info.dart';
import 'package:mahaly/utils/api_client.dart';

class AppConfigProvider with ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool _hasCheckedUpdate = false;

  bool get hasCheckedUpdate => _hasCheckedUpdate;

  AppUpdateInfo? _appUpdateInfo;

  AppUpdateInfo? get appUpdateInfo => _appUpdateInfo;

  bool get updateRequired => _appUpdateInfo?.updateRequired ?? false;

  String? get updateUrl => _appUpdateInfo?.updateUrl;

  bool get showWhatsappIcon => _appUpdateInfo?.showWhatsappIcon ?? true;

  Future<void> checkAppUpdate() async {
    if (_isLoading || _hasCheckedUpdate) return;

    _isLoading = true;
    notifyListeners();

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final buildNumber = packageInfo.buildNumber;
      final version = packageInfo.version;
      String platform;

      if (kIsWeb) {
        platform = 'web';
      } else if (Platform.isAndroid) {
        platform = 'android';
      } else if (Platform.isIOS) {
        platform = 'ios';
      } else if (Platform.isLinux) {
        platform = 'linux';
      } else if (Platform.isMacOS) {
        platform = 'macos';
      } else if (Platform.isWindows) {
        platform = 'windows';
      } else {
        platform = 'unknown';
      }

      _appUpdateInfo = await _checkAppUpdate(platform, buildNumber, version);
      _hasCheckedUpdate = true;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to check for app update: $e');
      }
      // Handle error case, maybe set default values
      _appUpdateInfo = AppUpdateInfo(
        updateRequired: false,
        showWhatsappIcon: true, // Default to true if check fails
        updateUrl: null,
      );
      _hasCheckedUpdate = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static Future<AppUpdateInfo> _checkAppUpdate(
      String platform, String buildNumber, String version) async {
    final response = await ApiClient.post(
      '/api/v1/app/check-update',
      {
        'platform': platform,
        'build_number': buildNumber,
        'version': version,
      },
    );
    if (response.data != null && response.data['data'] != null) {
      return AppUpdateInfo.fromJson(response.data['data']);
    } else {
      throw Exception(
          'Failed to check for app update: Invalid response format.');
    }
  }
}
