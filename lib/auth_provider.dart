import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/response/auth/success_response_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/services/auth_service.dart';
import 'package:mahaly/models/user_model.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/utils/token_manager.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/services/navigation_service.dart';
import 'package:mahaly/const/app_paths.dart';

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

  void changePhone() {
    _isOtpSent = false;
    _errorMessage = null;
    otpController.clear();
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
      final result = await AuthService.register(
        mobileNumber: getPhoneNumber,
        password: passwordController.text.trim(),
        name: nameController.text.trim(),
      );
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else {
        _isOtpSent = true;
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifyOtp(BuildContext context) async {
    _setLoading(true);
    try {
      final result = await AuthService.validateOtp(
        mobileNumber: getPhoneNumber,
        otp: otpController.text.trim(),
      );
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else if (result.data != null) {
        if (context.mounted) {
          await _handleSuccessfulLogin(context, result.data!);
        }
        _isOtpSent = false;
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginWithPhone(BuildContext context) async {
    _setLoading(true);
    try {
      final result = await AuthService.login(
        mobileNumber: getPhoneNumber,
        password: passwordController.text.trim(),
      );
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else if (result.data != null) {
        if (context.mounted) {
          await _handleSuccessfulLogin(context, result.data!);
        }
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendResetPasswordOtp() async {
    _setLoading(true);
    try {
      final result = await AuthService.sendResetPasswordOtp(
        mobileNumber: getPhoneNumber,
      );
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else {
        _isOtpSent = true;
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
      final result = await AuthService.resetPassword(
        mobileNumber: getPhoneNumber,
        otp: otpController.text.trim(),
        password: passwordController.text.trim(),
        passwordConfirmation: confirmPasswordController.text.trim(),
      );
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else {
        _isOtpSent = false;
        if (context.mounted) {
          GoRouter.of(context).pop();
        }
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resendOtp() async {
    _setLoading(true);
    try {
      final result = await AuthService.resendOtp(mobileNumber: getPhoneNumber);
      if (result.error != null) {
        _mapFailedResponse(result.error!);
      } else {
        _isOtpSent = true;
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

    if (context.mounted) {
      final permissionProvider = context.read<PermissionProvider>();
      await permissionProvider.initializePermissions(response.user);
    }

    notifyListeners();

    if (response.store == null) {
      NavigationService.instance.go(AppPaths.createStore);
    } else {
      NavigationService.instance.go(AppPaths.home);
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

      if (user != null) {
        _currentUser = user;
        if (context.mounted) {
          final permissionProvider = context.read<PermissionProvider>();
          await permissionProvider.initializePermissions(user);
        }
        notifyListeners();
        return true;
      } else {
        if (context.mounted) {
          await logout(context);
        }
        return false;
      }
    }
    if (context.mounted) {
      await logout(context, fromAutoLogin: true);
    }
    return false;
  }

  Future<void> logout(BuildContext context,
      {bool fromAutoLogin = false}) async {
    if (!fromAutoLogin) {
      try {
        await AuthService.logout();
      } catch (_) {}
    }
    await TokenManager.clearToken();
    await UserManager.clear();
    _currentUser = null;
    if (context.mounted) {
      context.read<PermissionProvider>().clearPermissions();
    }
    _autoLoginAttempted = false;
    NavigationService.instance.go(AppPaths.splash);
    notifyListeners();
  }

  void _mapFailedResponse(FailedResponseModel failed) {
    _errorMessage = failed.message;
    final name = failed.errors['name'];
    final mobile = failed.errors['mobile_number'];
    final password = failed.errors['password'];
    final otp = failed.errors['otp'];

    _nameError = name is List && name.isNotEmpty
        ? name.first.toString()
        : (name?.toString());
    _phoneError = mobile is List && mobile.isNotEmpty
        ? mobile.first.toString()
        : (mobile?.toString());
    _passwordError = password is List && password.isNotEmpty
        ? password.first.toString()
        : (password?.toString());
    if (otp != null) {
      // Prefer banner for OTP errors
      _errorMessage =
          otp is List && otp.isNotEmpty ? otp.first.toString() : otp.toString();
    }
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
