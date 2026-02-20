import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart'; // For GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/response_model.dart';
import 'package:mahaly/models/user_model.dart'; // Added for UserModel type
import 'package:mahaly/providers/permission_provider.dart'; // Added for PermissionProvider
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart'; // Added for context.read

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;
  bool _autoLoginAttempted = false; // Flag to prevent multiple auto-login runs

  String storeId = '';
  String storeName = 'عنوان التطبيق';
  String countryCode = '970';
  final phoneNumberController = TextEditingController();

  String get getPhoneNumber => countryCode + phoneNumberController.text;

  AuthProvider() {
    _currentUser = UserManager.user;
  }

  Future<BaseResponseModel?> signUpWithPhone(
    BuildContext context,
    String password,
    String name,
  ) async {
    try {
      final response = await ApiClient.post('/api/auth/register', {
        'mobile_number': getPhoneNumber,
        'password': password,
        'name': name,
      });
      if (response.statusCode == 200) {
        return null;
      } else {
        return AuthFailedResponseModel.fromJson(response.data);
      }
    } catch (e) {
      if (e is DioException) {
        return AuthFailedResponseModel.fromJson(e.response!.data);
      }
      errorSnackBar(context, "فشل التسجيل: $e");
      return null;
    }
  }

  Future<BaseResponseModel?> verifyOtp(BuildContext context, String otp) async {
    try {
      final response = await ApiClient.post('/api/auth/validate-otp', {
        'mobile_number': getPhoneNumber,
        'otp': otp,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(context, successResponse);
      } else {
        errorSnackBar(
            context, "فشل التحقق من رمز التحقق: " + response.data['message']);
      }
    } catch (e) {
      if (e is DioException) {
        return BaseResponseModel.fromJson(e.response!.data);
      }
      errorSnackBar(context, "فشل التحقق من رمز التحقق: $e");
    }
    return null;
  }

  Future<String?> loginWithPhone(BuildContext context, String password) async {
    try {
      final response = await ApiClient.post('/api/auth/login', {
        'mobile_number': getPhoneNumber,
        'password': password,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(context, successResponse);
      }
    } catch (e) {
      if (e is DioException) {
        FailedResponseModel failedResponse =
            FailedResponseModel.fromJson(e.response!.data);
        return failedResponse.message;
      } else {
        return "فشل تسجيل الدخول: $e";
      }
    }
    return null;
  }

  Future<void> _handleSuccessfulLogin(
      BuildContext context, SuccessResponseModel response) async {
    storeId = response.store?.id.toString() ?? '';
    storeName = response.store?.storeName ?? 'عنوان التطبيق';

    await TokenManager.saveToken(response.token);
    await UserManager.saveUser(response.user);
    await UserManager.saveStore(response.store);
    _currentUser = response.user;

    final permissionProvider = context.read<PermissionProvider>();
    await permissionProvider.initializePermissions(response.user);

    notifyListeners();

    if (response.store == null) {
      navigateTo('/create-store', forceGo: true);
    } else {
      navigateTo('/home', forceGo: true);
    }
  }

  Future<bool> tryAutoLogin(BuildContext context) async {
    if (_autoLoginAttempted) {
      return isLoggedIn;
    }
    _autoLoginAttempted = true;
    final token = await TokenManager.getToken();
    if (token != null && token.isNotEmpty) {
      final user = await UserManager.getUser();
      final store = await UserManager.getStore();

      if (user != null) {
        _currentUser = user;
        storeId = store?.id.toString() ?? '';
        storeName = store?.storeName ?? 'عنوان التطبيق';

        final permissionProvider = context.read<PermissionProvider>();
        await permissionProvider.initializePermissions(user);

        notifyListeners();
        return true;
      } else {
        _currentUser = null;
        await TokenManager.clearToken();
        context.read<PermissionProvider>().clearPermissions();
        notifyListeners();
        return false;
      }
    }
    _currentUser = null;
    context.read<PermissionProvider>().clearPermissions();
    notifyListeners();
    return false;
  }

  void signOut(BuildContext context) async {
    final response = await ApiClient.post('/api/auth/logout', {});
    if (response.statusCode == 200) {
      await TokenManager.clearToken();
      await UserManager.clear();
      _currentUser = null;
      context.read<PermissionProvider>().clearPermissions();
      _autoLoginAttempted = false; // Reset flag on sign out
      navigateTo('/', forceGo: true);
      notifyListeners();
    } else {
      errorSnackBar(context, "فشل تسجيل الخروج: " + response.data['message']);
    }
  }

  Future<void> sendResetPasswordOtp(BuildContext context) async {
    try {
      final response =
          await ApiClient.post('/api/auth/send-reset-password-otp', {
        'mobile_number': getPhoneNumber,
      });
      if (response.statusCode == 200) {
        successSnackBar(context,
            "تم إرسال رمز التحقق - يرجى التحقق من هاتفك للحصول على رمز التحقق");
      } else {
        errorSnackBar(
            context, "فشل إرسال رمز التحقق: " + response.data['message']);
      }
    } catch (e) {
      errorSnackBar(context, "فشل إرسال رمز التحقق: $e");
    }
  }

  Future<void> resetPassword(
      BuildContext context, String otp, String newPassword) async {
    try {
      final response = await ApiClient.post('/api/auth/reset-password', {
        'mobile_number': getPhoneNumber,
        'otp': otp,
        'password': newPassword,
        'password_confirmation': newPassword,
      });
      if (response.statusCode == 200) {
        successSnackBar(context, "تم إعادة تعيين كلمة المرور وتغييرها بنجاح");
        GoRouter.of(context).pop();
      } else {
        errorSnackBar(context,
            "فشل إعادة تعيين كلمة المرور: " + response.data['message']);
      }
    } catch (e) {
      errorSnackBar(context, "فشل إعادة تعيين كلمة المرور: $e");
    }
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }
}
