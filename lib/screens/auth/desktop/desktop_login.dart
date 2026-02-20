import 'package:flutter/material.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/router.dart';

class DesktopLoginContent extends StatelessWidget {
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

  const DesktopLoginContent({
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      child: TextFormField(
        controller: passwordController,
        obscureText: !isPasswordVisible,
        style: TextStyle(fontSize: Sizes.textSize_16),
        decoration: InputDecoration(
          labelText: 'كلمة المرور',
          errorText: passwordError,
          prefixIcon: Icon(Icons.lock_outline, size: Sizes.iconSize_24),
          suffixIcon: IconButton(
            icon: Icon(
              isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.grey.shade600,
              size: Sizes.iconSize_24,
            ),
            onPressed: onPasswordVisibilityToggle,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            borderSide: BorderSide(
                color: Colors.blue.shade400, width: Sizes.elevation_2),
          ),
          contentPadding: EdgeInsets.all(Sizes.paddingAll_16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'يرجى إدخال كلمة المرور';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildOtpForm(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_4),
          ),
        ],
      ),
      child: Column(
        key: const ValueKey('otpState'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'التحقق من رقم الهاتف',
            style: TextStyle(
              fontSize: Sizes.textSize_28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_24),
          AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
          SizedBox(height: Sizes.height_20),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, Sizes.offset_2),
                ),
              ],
            ),
            child: TextFormField(
              controller: otpController,
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                letterSpacing: 1.5,
              ),
              decoration: InputDecoration(
                labelText: 'رمز التحقق',
                prefixIcon:
                    Icon(Icons.password_outlined, size: Sizes.iconSize_24),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                  borderSide: BorderSide(
                      color: Colors.blue.shade400, width: Sizes.elevation_2),
                ),
                contentPadding: EdgeInsets.all(Sizes.paddingAll_16),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال رمز التحقق';
                }
                return null;
              },
            ),
          ),
          SizedBox(height: Sizes.height_32),
          SizedBox(
            height: Sizes.height_50,
            child: AuthCommon.buildPrimaryButton(
              text: 'تحقق من رمز التحقق',
              onPressed: isLoading ? null : onVerifyOtp,
            ),
          ),
          if (isLoading)
            Padding(
              padding: EdgeInsets.only(top: Sizes.paddingAll_16),
              child: LinearProgressIndicator(
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_4),
          ),
        ],
      ),
      child: Column(
        key: const ValueKey('loginState'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'تسجيل الدخول',
            style: TextStyle(
              fontSize: Sizes.textSize_28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_24),
          if (errorMessage != null)
            Container(
              margin: EdgeInsets.only(bottom: Sizes.height_16),
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                errorMessage!,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: Sizes.textSize_14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
          SizedBox(height: Sizes.height_20),
          _buildPasswordField(),
          SizedBox(height: Sizes.height_16),
          Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  navigateTo(AppPaths.resetPassword);
                },
                icon: Icon(Icons.password, size: Sizes.iconSize_16),
                label: Text(
                  'نسيت كلمة المرور؟',
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w500,
                    fontSize: Sizes.textSize_14,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_24),
          SizedBox(
            height: Sizes.height_50,
            child: AuthCommon.buildPrimaryButton(
              text: 'تسجيل الدخول',
              onPressed: isLoading ? null : onLogin,
            ),
          ),
          if (isLoading)
            Padding(
              padding: EdgeInsets.only(top: Sizes.paddingAll_16),
              child: LinearProgressIndicator(
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
              ),
            ),
        ],
      ),
    );
  }
}
