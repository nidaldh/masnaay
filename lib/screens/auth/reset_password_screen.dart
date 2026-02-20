import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/auth/auth_screen.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/screens/auth/desktop/desktop_reset_password.dart';
import 'package:mahaly/screens/auth/mobile/mobile_reset_password.dart';
import 'package:mahaly/widgets/app_logo.dart';

class ResetPasswordScreen extends AuthScreen {
  const ResetPasswordScreen({super.key});

  @override
  ResetPasswordScreenState createState() => ResetPasswordScreenState();
}

class ResetPasswordScreenState extends AuthScreenState<ResetPasswordScreen> {
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isOtpSent = false;
  bool isLoading = false;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  String? errorMessage;
  String? phoneError;

  @override
  void dispose() {
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    if (validateForm()) {
      setState(() => isLoading = true);
      try {
        await authController.sendResetPasswordOtp(context);
        setState(() => isOtpSent = true);
      } catch (e) {
        setState(() => errorMessage = e.toString());
        errorSnackBar(
            context, errorMessage ?? 'حدث خطأ أثناء إرسال رمز التحقق');
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  void _resetPassword() async {
    if (validateForm()) {
      if (newPasswordController.text != confirmPasswordController.text) {
        errorSnackBar(context, 'كلمات المرور غير متطابقة');
        return;
      }

      setState(() => isLoading = true);
      try {
        await authController.resetPassword(
          context, // Added context
          otpController.text.trim(),
          newPasswordController.text.trim(),
        );
        successSnackBar(context, 'تم تغيير كلمة المرور بنجاح');
        navigateTo('/', forceGo: true);
      } catch (e) {
        setState(() => errorMessage = e.toString());
        errorSnackBar(
            context, errorMessage ?? 'حدث خطأ أثناء إعادة تعيين كلمة المرور');
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget buildScreenContent(BuildContext context) {
    final content = ResponsiveUtils.isLargeScreen(context)
        ? DesktopResetPasswordContent(
            otpController: otpController,
            newPasswordController: newPasswordController,
            confirmPasswordController: confirmPasswordController,
            isOtpSent: isOtpSent,
            isLoading: isLoading,
            isPasswordVisible: isPasswordVisible,
            isConfirmPasswordVisible: isConfirmPasswordVisible,
            errorMessage: errorMessage,
            phoneError: phoneError,
            onPasswordVisibilityToggle: () {
              setState(() => isPasswordVisible = !isPasswordVisible);
            },
            onConfirmPasswordVisibilityToggle: () {
              setState(
                  () => isConfirmPasswordVisible = !isConfirmPasswordVisible);
            },
            onSendOtp: _sendOtp,
            onResetPassword: _resetPassword,
          )
        : MobileResetPasswordContent(
            otpController: otpController,
            newPasswordController: newPasswordController,
            confirmPasswordController: confirmPasswordController,
            isOtpSent: isOtpSent,
            isLoading: isLoading,
            isPasswordVisible: isPasswordVisible,
            isConfirmPasswordVisible: isConfirmPasswordVisible,
            errorMessage: errorMessage,
            phoneError: phoneError,
            onPasswordVisibilityToggle: () {
              setState(() => isPasswordVisible = !isPasswordVisible);
            },
            onConfirmPasswordVisibilityToggle: () {
              setState(
                  () => isConfirmPasswordVisible = !isConfirmPasswordVisible);
            },
            onSendOtp: _sendOtp,
            onResetPassword: _resetPassword,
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
            'إعادة تعيين كلمة المرور',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'تأكد من إدخال رقم هاتفك الصحيح لاستعادة حسابك',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
