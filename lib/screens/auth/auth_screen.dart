// lib/screens/auth/auth_screen.dart
import 'package:flutter/material.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/main.dart';

abstract class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
}

abstract class AuthScreenState<T extends AuthScreen> extends State<T> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController phoneNumberController = TextEditingController();
  final AuthProvider authController = Provider.of<AuthProvider>(mainContext);

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }

  Widget buildGradientContainer(BuildContext context) {
    return AuthCommon.buildGradientContainer(context);
  }

  Widget buildPhoneNumberField({String? errorText}) {
    return AuthCommon.buildPhoneNumberField(errorText: errorText);
  }

  Widget buildScreenContent(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        body: Stack(
          children: [
            buildGradientContainer(context),
            Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.25,
                  ),
                  child: buildFormContainer(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFormContainer(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_20,
      ),
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade400,
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: buildScreenContent(context),
      ),
    );
  }

  Key get formKey => _formKey ?? const ValueKey('authForm');

  bool validateForm() => _formKey.currentState?.validate() ?? false;
}