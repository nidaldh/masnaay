import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/screens/auth/widgets/auth_scaffold.dart';

import 'layouts/login_mobile_layout.dart';
import 'layouts/login_desktop_layout.dart';
import 'widgets/phone_login_form.dart';
import 'widgets/otp_verification_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
          final Widget form = authProvider.isOtpSent
              ? const OtpVerificationForm()
              : const PhoneLoginForm();

          final bool isLarge = ResponsiveUtils.isLargeScreen(context);

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: isLarge
                ? LoginDesktopLayout(child: form)
                : LoginMobileLayout(child: form),
          );
        },
      ),
    );
  }
}
