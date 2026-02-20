import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';

class AuthProvider extends ChangeNotifier {
  // Controllers
  final phoneNumberController = TextEditingController();
  final passwordController = TextEditingController();
  final otpController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // State
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isOtpSent = false;
  bool _autoLoginAttempted = false;

  // Errors
  String? _errorMessage;
  String? _nameError;
  String? _phoneError;
  String? _passwordError;

  // Country Code
  String _countryCode = '970';

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isOtpSent => _isOtpSent;

  String? get errorMessage => _errorMessage;
  String? get nameError => _nameError;
  String? get phoneError => _phoneError;
  String? get passwordError => _passwordError;

  String get countryCode => _countryCode;
  String get getPhoneNumber => _countryCode + phoneNumberController.text;

  AuthProvider() {
    _currentUser = UserManager.user;
  }

  // Setters
  void setCountryCode(String code) {
    _countryCode = code;
    notifyListeners();
  }

  void resetState() {
    _isLoading = false;
    _isOtpSent = false;
    _errorMessage = null;
    _nameError = null;
    _phoneError = null;
    _passwordError = null;
    phoneNumberController.clear();
    passwordController.clear();
    otpController.clear();
    nameController.clear();
    confirmPasswordController.clear();
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) {
      _errorMessage = null;
      _nameError = null;
      _phoneError = null;
      _passwordError = null;
    }
    notifyListeners();
  }

  Future<void> signUpWithPhone(BuildContext context) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/api/auth/register', {
        'mobile_number': getPhoneNumber,
        'password': passwordController.text.trim(),
        'name': nameController.text.trim(),
      });
      if (response.statusCode == 200) {
        _isOtpSent = true;
      } else {
        final failedResponse = AuthFailedResponseModel.fromJson(response.data);
        _nameError = failedResponse.data.name;
        _phoneError = failedResponse.data.mobileNumber;
        _passwordError = failedResponse.data.password;
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        final failedResponse =
            AuthFailedResponseModel.fromJson(e.response!.data);
        _nameError = failedResponse.data.name;
        _phoneError = failedResponse.data.mobileNumber;
        _passwordError = failedResponse.data.password;
        _errorMessage = failedResponse.message;
      } else {
        _errorMessage = "An unexpected error occurred.";
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifyOtp(BuildContext context) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/api/auth/validate-otp', {
        'mobile_number': getPhoneNumber,
        'otp': otpController.text.trim(),
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(context, successResponse);
        _isOtpSent = false;
      } else {
        final failedResponse = FailedResponseModel.fromJson(response.data);
        _errorMessage = failedResponse.message;
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        _errorMessage = FailedResponseModel.fromJson(e.response!.data).message;
      } else {
        _errorMessage = "OTP verification failed.";
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginWithPhone(BuildContext context) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/api/auth/login', {
        'mobile_number': getPhoneNumber,
        'password': passwordController.text.trim(),
      });
      if (response.statusCode == 200) {
        final successResponse = SuccessResponseModel.fromJson(response.data);
        await _handleSuccessfulLogin(context, successResponse);
      } else {
        final failedResponse = FailedResponseModel.fromJson(response.data);
        _errorMessage = failedResponse.message;
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        _errorMessage = FailedResponseModel.fromJson(e.response!.data).message;
      } else {
        _errorMessage = "Login failed.";
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendResetPasswordOtp() async {
    _setLoading(true);
    try {
      final response =
          await ApiClient.post('/api/auth/send-reset-password-otp', {
        'mobile_number': getPhoneNumber,
      });
      if (response.statusCode == 200) {
        _isOtpSent = true;
      } else {
        final failedResponse = FailedResponseModel.fromJson(response.data);
        _errorMessage = failedResponse.message;
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        _errorMessage = FailedResponseModel.fromJson(e.response!.data).message;
      } else {
        _errorMessage = "Failed to send OTP.";
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPassword(BuildContext context) async {
    _setLoading(true);
    if (passwordController.text != confirmPasswordController.text) {
      _errorMessage = "Passwords do not match.";
      _setLoading(false);
      return;
    }

    try {
      final response = await ApiClient.post('/api/auth/reset-password', {
        'mobile_number': getPhoneNumber,
        'otp': otpController.text.trim(),
        'password': passwordController.text.trim(),
        'password_confirmation': confirmPasswordController.text.trim(),
      });
      if (response.statusCode == 200) {
        _isOtpSent = false;
        GoRouter.of(context).pop();
      } else {
        final failedResponse = FailedResponseModel.fromJson(response.data);
        _errorMessage = failedResponse.message;
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        _errorMessage = FailedResponseModel.fromJson(e.response!.data).message;
      } else {
        _errorMessage = "Password reset failed.";
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _handleSuccessfulLogin(
      BuildContext context, SuccessResponseModel response) async {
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
        final permissionProvider = context.read<PermissionProvider>();
        await permissionProvider.initializePermissions(user);
        notifyListeners();
        return true;
      } else {
        await logout(context);
        return false;
      }
    }
    await logout(context, fromAutoLogin: true);
    return false;
  }

  Future<void> logout(BuildContext context,
      {bool fromAutoLogin = false}) async {
    if (!fromAutoLogin) {
      try {
        await ApiClient.post('/api/auth/logout', {});
      } catch (_) {}
    }
    await TokenManager.clearToken();
    await UserManager.clear();
    _currentUser = null;
    context.read<PermissionProvider>().clearPermissions();
    _autoLoginAttempted = false;
    navigateTo('/', forceGo: true);
    notifyListeners();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    passwordController.dispose();
    otpController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
