import 'package:flutter/material.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/router.dart';

class MobileLoginContent extends StatelessWidget {
  final TextEditingController passwordController;
  final TextEditingController nameController;
  final TextEditingController otpController;
  final bool isLoading;
  final bool isOtpSent;
  final bool isPasswordVisible;
  final String? errorMessage;
  final String? nameError;
  final String? phoneError;
  final String? passwordError;
  final VoidCallback onPasswordVisibilityToggle;
  final VoidCallback onLogin;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback onToggleRegistration;

  const MobileLoginContent({
    super.key,
    required this.passwordController,
    required this.nameController,
    required this.otpController,
    required this.isLoading,
    required this.isOtpSent,
    required this.isPasswordVisible,
    required this.errorMessage,
    required this.nameError,
    required this.phoneError,
    required this.passwordError,
    required this.onPasswordVisibilityToggle,
    required this.onLogin,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onToggleRegistration,
  });

  @override
  Widget build(BuildContext context) {
    if (isOtpSent) {
      return _buildOtpForm(context);
    }
    return _buildLoginForm(context);
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordController,
      obscureText: !isPasswordVisible,
      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        errorText: passwordError,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
            isPasswordVisible ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: onPasswordVisibilityToggle,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.0),
          borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.blue, width: 2.0),
          borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال كلمة المرور';
        }
        return null;
      },
    );
  }

  Widget _buildOtpForm(BuildContext context) {
    return Column(
      key: const ValueKey('otpState'),
      children: [
        AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
        SizedBox(height: Sizes.height_16),
        TextFormField(
          controller: otpController,
          decoration: InputDecoration(
            labelText: 'رمز التحقق',
            prefixIcon: const Icon(Icons.password_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال رمز التحقق';
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_20),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'تحقق من رمز التحقق',
            onPressed: isLoading ? null : onVerifyOtp,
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

  Widget _buildLoginForm(BuildContext context) {
    return Column(
      key: const ValueKey('loginState'),
      children: [
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
        SizedBox(height: Sizes.height_16),
        _buildPasswordField(),
        SizedBox(height: Sizes.height_8),
        Row(
          children: [
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                router.push('/reset-password');
              },
              icon: const Icon(Icons.password, size: 16),
              label: const Text(
                'نسيت كلمة المرور؟',
                style: TextStyle(color: Colors.blueGrey),
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_16),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'تسجيل الدخول',
            onPressed: isLoading ? null : onLogin,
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
}
