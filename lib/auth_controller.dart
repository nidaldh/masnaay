import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/response_model.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';

class AuthController extends GetxController {
  final ApiService _apiService = ApiService();
  String storeId = '';
  String storeName = 'App Title';
  late StoreType storeType;
  String countryCode = '970';
  final phoneNumberController = TextEditingController();

  Future<BaseResponseModel?> signUpWithPhone(
    String phoneNumber,
    String password,
    String name,
  ) async {
    try {
      final response = await _apiService.postRequest('/api/auth/register', {
        'mobile_number': phoneNumber,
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
      errorSnackBar("Sign Up Failed" + e.toString());
      return null;
    }
  }

  Future<void> _sendOtp(String phoneNumber) async {
    try {
      final response = await _apiService.postRequest('/send-otp', {
        'mobile_number': phoneNumber,
      });
      if (response.statusCode == 200) {
        // Handle successful OTP send
      } else {
        errorSnackBar("Send OTP Failed" + response.data['message']);
      }
    } catch (e) {
      errorSnackBar("Send OTP Failed" + e.toString());
    }
  }

  Future<BaseResponseModel?> verifyOtp(String phoneNumber, String otp) async {
    try {
      final response = await _apiService.postRequest('/api/auth/validate-otp', {
        'mobile_number': phoneNumber,
        'otp': otp,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(successResponse);
      } else {
        errorSnackBar("OTP Verification Failed" + response.data['message']);
      }
    } catch (e) {
      if (e is DioException) {
        return BaseResponseModel.fromJson(e.response!.data);
      }
      errorSnackBar("OTP Verification Failed" + e.toString());
    }
    return null;
  }

  Future<void> loginWithPhone(String password) async {
    try {
      final response = await _apiService.postRequest('/api/auth/login', {
        'mobile_number': countryCode + phoneNumberController.text,
        'password': password,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(successResponse);
      }
    } catch (e) {
      if (e is DioException) {
        errorSnackBar(
            "Login Failed" + (e.response?.data['message'] ?? e.message));
      } else {
        errorSnackBar("Login Failed" + e.toString());
      }
    }
  }

  Future<void> _handleSuccessfulLogin(SuccessResponseModel response) async {
    storeId = response.store?.id.toString() ?? '';
    storeName = response.store?.storeName ?? 'App Title';

    await TokenManager.saveToken(response.token);
    await UserManager.saveUser(response.user);
    await UserManager.saveStore(response.store);

    if (response.store == null) {
      router.go('/create-store');
    } else {
      router.go('/home');
    }
  }

  void signOut() async {
    final response = await _apiService.postRequest('/api/auth/logout', {});
    if (response.statusCode == 200) {
      await TokenManager.clearToken();
      await UserManager.clear();
      router.go('/');
    } else {
      errorSnackBar("Sign Out Failed:" + response.data['message']);
    }
  }

  Future<void> sendResetPasswordOtp() async {
    try {
      final response =
          await _apiService.postRequest('/api/auth/send-reset-password-otp', {
        'mobile_number': countryCode + phoneNumberController.text,
      });
      if (response.statusCode == 200) {
        errorSnackBar("OTP Sent" + "Please check your phone for the OTP.");
      } else {
        errorSnackBar("Send OTP Failed" + response.data['message']);
      }
    } catch (e) {
      errorSnackBar("Send OTP Failed" + e.toString());
    }
  }

  Future<void> resetPassword(String otp, String newPassword) async {
    try {
      final response =
          await _apiService.postRequest('/api/auth/reset-password', {
        'mobile_number': countryCode + phoneNumberController.text,
        'otp': otp,
        'password': newPassword,
        'password_confirmation': newPassword,
      });
      if (response.statusCode == 200) {
        successSnackBar(
            "Password Reset" + "Your password has been reset successfully.");
        router.pop();
      } else {
        errorSnackBar("Reset Password Failed" + response.data['message']);
      }
    } catch (e) {
      errorSnackBar("Reset Password Failed" + e.toString());
    }
  }
}
