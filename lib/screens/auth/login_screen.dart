import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/auth/widgets/auth_scaffold.dart';
import 'package:mahaly/screens/auth/widgets/custom_phone_number_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/custom_password_field.dart';
import 'package:mahaly/widgets/common/primary_button.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: authProvider.isOtpSent
                ? _buildOtpForm(authProvider)
                : _buildLoginForm(authProvider),
          );
        },
      ),
    );
  }

  Widget _buildLoginForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey('loginForm'),
      children: [
        CustomPhoneNumberField(errorText: authProvider.phoneError),
        SizedBox(height: Sizes.height_16),
        CustomPasswordField(
          controller: authProvider.passwordController,
          errorText: authProvider.passwordError,
          labelText: 'auth.fields.password'.tr(),
        ),
        SizedBox(height: Sizes.height_8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => navigateTo(AppPaths.resetPassword),
            child: Text('auth.messages.forgot_password'.tr()),
          ),
        ),
        SizedBox(height: Sizes.height_16),
        if (authProvider.errorMessage != null) ...[
          Text(
            authProvider.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_16),
        ],
        PrimaryButton(
          text: 'auth.buttons.login'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    authProvider.loginWithPhone(context);
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }

  Widget _buildOtpForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey('otpForm'),
      children: [
        Text('auth.messages.enter_otp_code'.tr(), textAlign: TextAlign.center),
        SizedBox(height: Sizes.height_24),
        TextFormField(
          controller: authProvider.otpController,
          decoration: InputDecoration(
            labelText: 'auth.fields.otp_code'.tr(),
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'auth.validation.otp_required'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_24),
        PrimaryButton(
          text: 'auth.buttons.verify_otp'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    authProvider.verifyOtp(context);
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }
}
