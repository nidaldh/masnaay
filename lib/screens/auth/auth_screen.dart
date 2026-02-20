import 'package:flutter/material.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/screens/auth/responsive_auth_container.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/main.dart';

abstract class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
}

abstract class AuthScreenState<T extends AuthScreen> extends State<T> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController phoneNumberController = TextEditingController();
  late final AuthProvider authController;

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }

  @override
  initState() {
    super.initState();
    authController = Provider.of<AuthProvider>(context, listen: false);
  }

  Widget buildGradientContainer(BuildContext context) {
    return AuthCommon.buildGradientContainer(context);
  }

  Widget buildPhoneNumberField({String? errorText}) {
    return AuthCommon.buildPhoneNumberField(context, errorText: errorText);
  }

  Widget buildScreenContent(BuildContext context);

  Widget? buildSideContent(BuildContext context) => null;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: ResponsiveAuthContainer(
                formContent: Form(
                  key: _formKey,
                  child: buildScreenContent(context),
                ),
                sideContent: buildSideContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Key get formKey => _formKey;

  bool validateForm() => _formKey.currentState?.validate() ?? false;
}
