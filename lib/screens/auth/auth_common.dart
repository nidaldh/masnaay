// lib/widgets/auth/auth_common.dart
import 'package:flutter/material.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/auth/phone_number_field.dart';
import 'package:mahaly/widgets/app_logo.dart';
import 'package:provider/provider.dart';

class AuthCommon {
  static Widget buildGradientContainer(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.3,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF73AEF5), Color(0xFF61A4F1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

          ],
        ),
      ),
    );
  }

  static Widget buildPhoneNumberField(BuildContext context,
      {String? errorText}) {
    final authController = Provider.of<AuthProvider>(context, listen: false);
    return CustomPhoneNumberField(
      authController: authController,
      changeCountryCode: (code) {
        authController.countryCode = code;
      },
      errorText: errorText,
    );
  }

  static Widget buildPrimaryButton({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    final buttonContent = icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              SizedBox(width: 8),
              Text(text),
            ],
          )
        : Text(text);

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_12,
        ),
        minimumSize: const Size(double.infinity, 50),
        disabledBackgroundColor: Colors.grey.shade300,
      ),
      onPressed: onPressed,
      child: buttonContent,
    );
  }
}
