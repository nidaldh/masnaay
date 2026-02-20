import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/primary_button.dart';
import 'error_banner.dart';
import 'otp_pin_input.dart';

class OtpVerificationForm extends StatelessWidget {
  const OtpVerificationForm({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = Provider.of<AuthProvider>(context);
    final ValueNotifier<int> secondsLeft = ValueNotifier<int>(60);
    void startTimer() {
      secondsLeft.value = 60;
      Future.doWhile(() async {
        await Future.delayed(const Duration(seconds: 1));
        if (secondsLeft.value <= 0) return false;
        secondsLeft.value = secondsLeft.value - 1;
        return secondsLeft.value > 0;
      });
    }

    return Column(
      key: const ValueKey('otpForm'),
      children: [
        if (authProvider.errorMessage != null) ...[
          ErrorBanner(
            message: authProvider.errorMessage!,
          ),
          SizedBox(height: Sizes.height_16),
        ],
        Text('enterOtpCode'.tr(), textAlign: TextAlign.center),
        SizedBox(height: Sizes.height_24),
        AbsorbPointer(
          absorbing: authProvider.isLoading,
          child: OtpPinInput(
            overallKey: const ValueKey('login_otp_pin_input'),
            controller: authProvider.otpController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'otpRequired'.tr();
              }
              return null;
            },
          ),
        ),
        SizedBox(height: Sizes.height_24),
        ValueListenableBuilder<int>(
          valueListenable: secondsLeft,
          builder: (context, value, _) {
            final canResend = value <= 0 && !authProvider.isLoading;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!canResend)
                  Text('resendIn'.tr(namedArgs: {'seconds': value.toString()}))
                else
                  TextButton(
                    onPressed: () async {
                      startTimer();
                      await authProvider.resendOtp();
                    },
                    child: Text('resendCode'.tr()),
                  ),
              ],
            );
          },
        ),
        TextButton(
          onPressed: authProvider.isLoading ? null : authProvider.changePhone,
          child: Text('changePhone'.tr()),
        ),
        SizedBox(height: Sizes.height_8),
        PrimaryButton(
          text: 'verifyOtp'.tr(),
          onPressed: authProvider.isLoading
              ? null
              : () {
                  final formState = Form.maybeOf(context);
                  if (formState?.validate() ?? false) {
                    authProvider.verifyOtp(context);
                  }
                },
          isLoading: authProvider.isLoading,
        ),
      ],
    );
  }
}
