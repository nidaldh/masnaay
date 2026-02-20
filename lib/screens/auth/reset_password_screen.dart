import 'package:flutter/material.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/screens/auth/auth_screen.dart';
import 'package:mahaly/screens/auth/responsive_auth_container.dart';
import 'package:mahaly/utils/sizes.dart';

class ResetPasswordScreen extends AuthScreen {
  const ResetPasswordScreen({super.key});

  @override
  ResetPasswordScreenState createState() => ResetPasswordScreenState();
}

class ResetPasswordScreenState extends AuthScreenState<ResetPasswordScreen> {
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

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
        await authController.sendResetPasswordOtp();
        setState(() => isOtpSent = true);
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  void _resetPassword() async {
    if (validateForm()) {
      if (newPasswordController.text != confirmPasswordController.text) {
        _showErrorSnackBar('كلمات المرور غير متطابقة');
        return;
      }

      setState(() => isLoading = true);
      try {
        await authController.resetPassword(
          otpController.text.trim(),
          newPasswordController.text.trim(),
        );
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تغيير كلمة المرور بنجاح'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Navigate back or to login
        Navigator.pop(context);
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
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

  Widget _buildPhoneForm() {
    return Column(
      key: const ValueKey('phoneState'),
      children: [
        const Text(
          'استعادة كلمة المرور',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'أدخل رقم هاتفك لإرسال رمز التحقق',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        buildPhoneNumberField(errorText: phoneError),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'إرسال رمز التحقق',
            onPressed: isLoading ? null : _sendOtp,
          ),
        ),
        if (isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(),
          ),
        SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('العودة لتسجيل الدخول'),
        ),
      ],
    );
  }

  Widget _buildResetForm() {
    return Column(
      key: const ValueKey('resetState'),
      children: [
        const Text(
          'إعادة تعيين كلمة المرور',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'أدخل رمز التحقق وكلمة المرور الجديدة',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        buildPhoneNumberField(errorText: phoneError),
        const SizedBox(height: 16),
        TextFormField(
          controller: otpController,
          decoration: InputDecoration(
            labelText: 'رمز التحقق',
            prefixIcon: const Icon(Icons.password_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال رمز التحقق';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: newPasswordController,
          obscureText: !isPasswordVisible,
          decoration: InputDecoration(
            labelText: 'كلمة المرور الجديدة',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  isPasswordVisible = !isPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال كلمة المرور الجديدة';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: confirmPasswordController,
          obscureText: !isConfirmPasswordVisible,
          decoration: InputDecoration(
            labelText: 'تأكيد كلمة المرور',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  isConfirmPasswordVisible = !isConfirmPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى تأكيد كلمة المرور';
            }
            if (value != newPasswordController.text) {
              return 'كلمات المرور غير متطابقة';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'إعادة تعيين كلمة المرور',
            onPressed: isLoading ? null : _resetPassword,
          ),
        ),
        if (isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  @override
  Widget buildFormContainer(BuildContext context) {
    return ResponsiveAuthContainer(
      child: Form(
        key: formKey,
        child: buildScreenContent(context),
      ),
    );
  }

  @override
  Widget buildScreenContent(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: isOtpSent ? _buildResetForm() : _buildPhoneForm(),
    );
  }
}