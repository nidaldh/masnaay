import 'package:flutter/material.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive_utils.dart';

class DesktopResetPasswordContent extends StatelessWidget {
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

  const DesktopResetPasswordContent({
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    String? errorText,
    String? Function(String?)? validator,
  }) {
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
        controller: controller,
        obscureText: !isVisible,
        style: TextStyle(fontSize: Sizes.textSize_16),
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          prefixIcon: Icon(Icons.lock_outline, size: Sizes.iconSize_24),
          suffixIcon: IconButton(
            icon: Icon(
              isVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.grey.shade600,
              size: Sizes.iconSize_24,
            ),
            onPressed: onToggleVisibility,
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
        validator: validator ??
            (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال كلمة المرور';
              }
              return null;
            },
      ),
    );
  }

  Widget _buildPhoneForm(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        width: ResponsiveUtils.getContainerWidth(context),
        padding: EdgeInsets.all(Sizes.paddingAll_32),
        margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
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
          key: const ValueKey('phoneState'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'استعادة كلمة المرور',
              style: TextStyle(
                fontSize: Sizes.textSize_28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_24),
            Text(
              'أدخل رقم هاتفك لإرسال رمز التحقق',
              style: TextStyle(
                color: Colors.grey,
                fontSize: Sizes.textSize_16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_32),
            AuthCommon.buildPhoneNumberField(context, errorText: phoneError),
            SizedBox(height: Sizes.height_32),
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
            SizedBox(
              height: Sizes.height_50,
              child: AuthCommon.buildPrimaryButton(
                text: 'إرسال رمز التحقق',
                onPressed: isLoading ? null : onSendOtp,
              ),
            ),
            if (isLoading)
              Padding(
                padding: EdgeInsets.only(top: Sizes.paddingAll_16),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.grey.shade200,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
                ),
              ),
            SizedBox(height: Sizes.height_24),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, size: Sizes.iconSize_16),
                label: Text(
                  'العودة لتسجيل الدخول',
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResetForm(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        width: ResponsiveUtils.getContainerWidth(context),
        padding: EdgeInsets.all(Sizes.paddingAll_32),
        margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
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
          key: const ValueKey('resetState'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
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
            SizedBox(height: Sizes.height_24),
            Container(
              margin: EdgeInsets.only(bottom: Sizes.height_24),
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
            _buildPasswordField(
              controller: newPasswordController,
              label: 'كلمة المرور الجديدة',
              isVisible: isPasswordVisible,
              onToggleVisibility: onPasswordVisibilityToggle,
            ),
            SizedBox(height: Sizes.height_24),
            _buildPasswordField(
              controller: confirmPasswordController,
              label: 'تأكيد كلمة المرور',
              isVisible: isConfirmPasswordVisible,
              onToggleVisibility: onConfirmPasswordVisibilityToggle,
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
            SizedBox(height: Sizes.height_32),
            SizedBox(
              height: Sizes.height_50,
              child: AuthCommon.buildPrimaryButton(
                text: 'إعادة تعيين كلمة المرور',
                onPressed: isLoading ? null : onResetPassword,
              ),
            ),
            if (isLoading)
              Padding(
                padding: EdgeInsets.only(top: Sizes.paddingAll_16),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.grey.shade200,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
