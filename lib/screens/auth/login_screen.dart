import 'package:flutter/material.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/screens/auth/auth_screen.dart';
import 'package:mahaly/screens/auth/desktop/desktop_login.dart';
import 'package:mahaly/screens/auth/mobile/mobile_login.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/widgets/app_logo.dart';

class LoginScreen extends AuthScreen {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends AuthScreenState<LoginScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  bool isOtpSent = false;
  bool isPasswordVisible = false;

  String? errorMessage;
  String? nameError;
  String? phoneError;
  String? passwordError;

  @override
  void dispose() {
    passwordController.dispose();
    nameController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String? message) {
    if (message == null || message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _login() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        final resString = await authController.loginWithPhone(
          context, // Added context
          passwordController.text.trim(),
        );
        if (resString != null) {
          setState(() => errorMessage = resString);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _signUp() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        nameError = null;
        phoneError = null;
        passwordError = null;
      });
      try {
        final response = await authController.signUpWithPhone(
          context, // Added context
          passwordController.text.trim(),
          nameController.text.trim(),
        );
        if (response is AuthFailedResponseModel) {
          setState(() {
            nameError = response.data.name;
            phoneError = response.data.mobileNumber;
            passwordError = response.data.password;
          });
        } else {
          setState(() => isOtpSent = true);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        final response = await authController.verifyOtp(
          context, // Added context
          otpController.text.trim(),
        );
        if (response is AuthFailedResponseModel) {
          setState(() => phoneError = response.data.mobileNumber);
        } else {
          setState(() => isOtpSent = false);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget buildScreenContent(BuildContext context) {
    final content = ResponsiveUtils.isLargeScreen(context)
        ? DesktopLoginContent(
            passwordController: passwordController,
            nameController: nameController,
            otpController: otpController,
            isLoading: isLoading,
            isOtpSent: isOtpSent,
            isPasswordVisible: isPasswordVisible,
            errorMessage: errorMessage,
            nameError: nameError,
            phoneError: phoneError,
            passwordError: passwordError,
            onPasswordVisibilityToggle: () {
              setState(() => isPasswordVisible = !isPasswordVisible);
            },
            onLogin: _login,
            onSendOtp: _signUp,
            onVerifyOtp: _verifyOtp,
            onToggleRegistration: () {
              setState(() => isOtpSent = false);
            },
          )
        : MobileLoginContent(
            passwordController: passwordController,
            nameController: nameController,
            otpController: otpController,
            isLoading: isLoading,
            isOtpSent: isOtpSent,
            isPasswordVisible: isPasswordVisible,
            errorMessage: errorMessage,
            nameError: nameError,
            phoneError: phoneError,
            passwordError: passwordError,
            onPasswordVisibilityToggle: () {
              setState(() => isPasswordVisible = !isPasswordVisible);
            },
            onLogin: _login,
            onSendOtp: _signUp,
            onVerifyOtp: _verifyOtp,
            onToggleRegistration: () {
              setState(() => isOtpSent = false);
            },
          );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: content,
    );
  }

  @override
  Widget? buildSideContent(BuildContext context) {
    if (!ResponsiveUtils.isLargeScreen(context)) return null;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppLogo(size: 120),
          const SizedBox(height: 24),
          Text(
            'مرحباً بكم في برنامج محلي',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
