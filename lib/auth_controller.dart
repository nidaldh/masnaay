import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/store_type.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/response_model.dart';
import 'package:mahaly/screens/home_screen.dart';
import 'package:mahaly/screens/create_store_screen.dart';
import 'package:mahaly/screens/splash_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';

class AuthController extends GetxController {
  static AuthController instance = Get.find();
  final ApiService _apiService = ApiService();
  String storeId = '';
  String storeName = 'App Title';
  late StoreType storeType;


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
      Get.snackbar("Sign Up Failed", e.toString());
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
        Get.snackbar("Send OTP Failed", response.data['message']);
      }
    } catch (e) {
      Get.snackbar("Send OTP Failed", e.toString());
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
        Get.snackbar("OTP Verification Failed", response.data['message']);
      }
    } catch (e) {
      if (e is DioException) {
        return BaseResponseModel.fromJson(e.response!.data);
      }
      Get.snackbar("OTP Verification Failed", e.toString());
    }
    return null;
  }

  Future<void> loginWithPhone(String phoneNumber, String password) async {
    try {
      final response = await _apiService.postRequest('/api/auth/login', {
        'mobile_number': phoneNumber,
        'password': password,
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(successResponse);
      }
    } catch (e) {
      if (e is DioException) {
        Get.snackbar("Login Failed", e.response!.data['message']);
      } else {
        Get.snackbar("Login Failed", e.toString());
      }
    }
  }

  Future<void> _handleSuccessfulLogin(SuccessResponseModel response) async {
    storeId = response.store?.id.toString() ?? '';
    storeName = response.store?.storeName ?? 'App Title';

    // Save the token
    await TokenManager.saveToken(response.token);

    // Save user and store data
    await UserManager.saveUser(response.user);
    await UserManager.saveStore(response.store);

    if (response.store == null) {
      Get.offAll(() => const CreateStoreScreen());
    } else {
      Get.offAll(() => const HomeScreen());
    }
  }

  void signOut() async {
    final response = await _apiService.postRequest('/api/auth/logout', {});
    if (response.statusCode == 200) {
      await TokenManager.clearToken();
      await UserManager.clear();
      Get.offAll(() => const SplashScreen());
    } else {
      Get.snackbar("Sign Out Failed", response.data['message']);
    }
  }
}
