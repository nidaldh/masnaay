import 'package:flutter/material.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/utils/sizes.dart';

class MobileResetPasswordContent extends StatelessWidget {
  final TextEditingController otpController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool isOtpSent;
  final bool isLoading;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final String? errorMessage;
  final String? phoneError;
  final VoidCallback onPasswordVisibilityToggle;
  final VoidCallback onConfirmPasswordVisibilityToggle;
  final VoidCallback onSendOtp;
  final VoidCallback onResetPassword;

  const MobileResetPasswordContent({
    super.key,
    required this.otpController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.isOtpSent,
    required this.isLoading,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.errorMessage,
    required this.phoneError,
    required this.onPasswordVisibilityToggle,
    required this.onConfirmPasswordVisibilityToggle,
    required this.onSendOtp,
    required this.onResetPassword,
  });

  @override
  Widget build(BuildContext context) {
    if (isOtpSent) {
      return _buildResetForm(context);
    }
    return _buildPhoneForm(context);
  }

  Widget _buildPhoneForm(BuildContext context) {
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
        AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'إرسال رمز التحقق',
            onPressed: isLoading ? null : onSendOtp,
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

  Widget _buildResetForm(BuildContext context) {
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
        AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
        const SizedBox(height: 16),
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
                isConfirmPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: onConfirmPasswordVisibilityToggle,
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
            onPressed: isLoading ? null : onResetPassword,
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
