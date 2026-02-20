import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/auth/widgets/custom_phone_number_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/custom_password_field.dart';
import 'package:mahaly/widgets/common/primary_button.dart';
import 'error_banner.dart';

class PhoneLoginForm extends StatelessWidget {
  const PhoneLoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = Provider.of<AuthProvider>(context);

    return Column(
      key: const ValueKey('loginForm'),
      children: [
        if (authProvider.errorMessage != null) ...[
          ErrorBanner(
            message: authProvider.errorMessage!,
          ),
          SizedBox(height: Sizes.height_16),
        ],
        AbsorbPointer(
          absorbing: authProvider.isLoading,
          child: CustomPhoneNumberField(
            errorText: authProvider.phoneError,
            phoneFieldKey: const ValueKey('login_phone_field'),
            countryCodeDropdownKey:
                const ValueKey('login_country_code_dropdown'),
          ),
        ),
        SizedBox(height: Sizes.height_16),
        AbsorbPointer(
          absorbing: authProvider.isLoading,
          child: CustomPasswordField(
            textFieldKey: const ValueKey('login_password_field'),
            controller: authProvider.passwordController,
            errorText: authProvider.passwordError,
            labelText: 'password'.tr(),
          ),
        ),
        SizedBox(height: Sizes.height_8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => navigateTo(AppPaths.resetPassword),
            child: Text('forgotPassword'.tr()),
          ),
        ),
        SizedBox(height: Sizes.height_16),
        PrimaryButton(
          text: 'login'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  final formState = Form.maybeOf(context);
                  if (formState?.validate() ?? false) {
                    authProvider.loginWithPhone(context);
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }
}
