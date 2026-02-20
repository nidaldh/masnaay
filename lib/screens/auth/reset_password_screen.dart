import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/screens/auth/widgets/auth_scaffold.dart';
import 'package:mahaly/screens/auth/widgets/custom_phone_number_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/custom_password_field.dart';
import 'package:mahaly/widgets/common/primary_button.dart';
import 'package:provider/provider.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).resetState();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      formKey: _formKey,
      showBackButton: true,
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: authProvider.isOtpSent
                ? _buildResetForm(authProvider)
                : _buildPhoneForm(authProvider),
          );
        },
      ),
    );
  }

  Widget _buildPhoneForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey('phoneForm'),
      children: [
        Text(
          'auth.messages.enterPhoneForOtp'.tr(),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: Sizes.height_24),
        CustomPhoneNumberField(errorText: authProvider.phoneError),
        SizedBox(height: Sizes.height_24),
        PrimaryButton(
          text: 'auth.buttons.sendOtp'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    authProvider.sendResetPasswordOtp();
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }

  Widget _buildResetForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey('resetForm'),
      children: [
        TextFormField(
          controller: authProvider.otpController,
          decoration: InputDecoration(
            labelText: 'auth.fields.otpCode'.tr(),
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'auth.validation.otpRequired'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_16),
        CustomPasswordField(
          controller: authProvider.passwordController,
          labelText: 'auth.fields.newPassword'.tr(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'auth.validation.newPasswordRequired'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_16),
        CustomPasswordField(
          controller: authProvider.confirmPasswordController,
          labelText: 'auth.fields.confirmPassword'.tr(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'auth.validation.confirmPasswordRequired'.tr();
            }
            if (value != authProvider.passwordController.text) {
              return 'auth.validation.passwordsNotMatch'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_24),
        PrimaryButton(
          text: 'auth.buttons.resetPassword'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    authProvider.resetPassword(context);
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }
}
