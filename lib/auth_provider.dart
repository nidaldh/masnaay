import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/response/response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';

class AuthProvider extends ChangeNotifier {
  String storeId = '';
  String storeName = 'عنوان التطبيق';
  String countryCode = '970';
  final phoneNumberController = TextEditingController();

  String get getPhoneNumber => countryCode + phoneNumberController.text;

  Future<BaseResponseModel?> signUpWithPhone(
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
      errorSnackBar("فشل التسجيل: $e");
      return null;
    }
  }

  Future<BaseResponseModel?> verifyOtp(String otp) async {
    try {
      final response = await ApiClient.post('/api/auth/validate-otp', {
        'mobile_number': getPhoneNumber,
        'otp': otp,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(successResponse);
      } else {
        errorSnackBar("فشل التحقق من رمز التحقق: " + response.data['message']);
      }
    } catch (e) {
      if (e is DioException) {
        return BaseResponseModel.fromJson(e.response!.data);
      }
      errorSnackBar("فشل التحقق من رمز التحقق: $e");
    }
    return null;
  }

  Future<String?> loginWithPhone(String password) async {
    try {
      final response = await ApiClient.post('/api/auth/login', {
        'mobile_number': getPhoneNumber,
        'password': password,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(successResponse);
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

  Future<void> _handleSuccessfulLogin(SuccessResponseModel response) async {
    storeId = response.store?.id.toString() ?? '';
    storeName = response.store?.storeName ?? 'عنوان التطبيق';

    await TokenManager.saveToken(response.token);
    await UserManager.saveUser(response.user);
    await UserManager.saveStore(response.store);

    notifyListeners();

    if (response.store == null) {
      router.go('/create-store');
    } else {
      router.go('/home');
    }
  }

  void signOut() async {
    final response = await ApiClient.post('/api/auth/logout', {});
    if (response.statusCode == 200) {
      await TokenManager.clearToken();
      await UserManager.clear();
      router.go('/');
      notifyListeners();
    } else {
      errorSnackBar("فشل تسجيل الخروج: " + response.data['message']);
    }
  }

  Future<void> sendResetPasswordOtp() async {
    try {
      final response =
          await ApiClient.post('/api/auth/send-reset-password-otp', {
        'mobile_number': getPhoneNumber,
      });
      if (response.statusCode == 200) {
        successSnackBar("تم إرسال رمز التحقق - يرجى التحقق من هاتفك للحصول على رمز التحقق");
      } else {
        errorSnackBar("فشل إرسال رمز التحقق: " + response.data['message']);
      }
    } catch (e) {
      errorSnackBar("فشل إرسال رمز التحقق: $e");
    }
  }

  Future<void> resetPassword(String otp, String newPassword) async {
    try {
      final response = await ApiClient.post('/api/auth/reset-password', {
        'mobile_number': getPhoneNumber,
        'otp': otp,
        'password': newPassword,
        'password_confirmation': newPassword,
      });
      if (response.statusCode == 200) {
        successSnackBar("تم إعادة تعيين كلمة المرور وتغييرها بنجاح");
        router.pop();
      } else {
        errorSnackBar("فشل إعادة تعيين كلمة المرور: " + response.data['message']);
      }
    } catch (e) {
      errorSnackBar("فشل إعادة تعيين كلمة المرور: $e");
    }
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }
}
