import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/screens/auth/auth_common.dart';
import 'package:mahaly/screens/auth/responsive_auth_container.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/auth/auth_screen.dart';

class LoginScreen extends AuthScreen {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends AuthScreenState<LoginScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  bool isRegistering = false;
  bool isOtpSent = false;
  bool isPasswordVisible = false;

  String? errorMessage;
  String? nameError;
  String? phoneError;
  String? passwordError;

  @override
  void dispose() {
    // Dispose controllers without accessing inherited widgets
    passwordController.dispose();
    nameController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String? message) {
    if (message == null || message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _login() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        final resString = await authController.loginWithPhone(
          passwordController.text.trim(),
        );
        if (resString != null) {
          setState(() => errorMessage = resString);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _signUp() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        nameError = null;
        phoneError = null;
        passwordError = null;
      });
      try {
        final response = await authController.signUpWithPhone(
          passwordController.text.trim(),
          nameController.text.trim(),
        );
        if (response is AuthFailedResponseModel) {
          setState(() {
            nameError = response.data.name;
            phoneError = response.data.mobileNumber;
            passwordError = response.data.password;
          });
        } else {
          setState(() => isOtpSent = true);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (validateForm()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        final response = await authController.verifyOtp(
          otpController.text.trim(),
        );
        if (response is AuthFailedResponseModel) {
          setState(() => phoneError = response.data.mobileNumber);
        } else {
          setState(() => isOtpSent = false);
        }
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordController,
      obscureText: !isPasswordVisible,
      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        errorText: passwordError,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.0),
          borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.blue, width: 2.0),
          borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
        ),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
            isPasswordVisible ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              isPasswordVisible = !isPasswordVisible;
            });
          },
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال كلمة المرور';
        }
        return null;
      },
    );
  }

  Widget _buildOtpForm() {
    return Column(
      key: const ValueKey('otpState'),
      children: [
        buildPhoneNumberField(errorText: phoneError),
        SizedBox(height: Sizes.height_16),
        TextFormField(
          controller: otpController,
          decoration: InputDecoration(
            labelText: 'رمز التحقق',
            prefixIcon: const Icon(Icons.password_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال رمز التحقق';
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_20),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'تحقق من رمز التحقق',
            onPressed: isLoading ? null : _verifyOtp,
          ),
        ),
        if (isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      key: const ValueKey('registerState'),
      children: [
        buildPhoneNumberField(errorText: phoneError),
        SizedBox(height: Sizes.height_16),
        TextFormField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'الاسم',
            errorText: nameError,
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 1.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.blue, width: 2.0),
              borderRadius: BorderRadius.all(Radius.circular(Sizes.radius_10)),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال الاسم';
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.height_16),
        _buildPasswordField(),
        SizedBox(height: Sizes.height_20),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'إنشاء حساب',
            onPressed: isLoading ? null : _signUp,
          ),
        ),
        if (isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(),
          ),
        SizedBox(height: Sizes.height_20),
        TextButton.icon(
          onPressed: () {
            setState(() {
              isRegistering = false;
              isOtpSent = false;
            });
          },
          icon: const Icon(Icons.login),
          label: const Text('لديك حساب بالفعل؟ تسجيل الدخول'),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      key: const ValueKey('loginState'),
      children: [
        //errorMessage
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        buildPhoneNumberField(errorText: phoneError),
        SizedBox(height: Sizes.height_16),
        _buildPasswordField(),
        SizedBox(height: Sizes.height_8),
        Row(
          children: [
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                router.push('/reset-password');
              },
              icon: const Icon(Icons.password, size: 16),
              label: const Text(
                'نسيت كلمة المرور؟',
                style: TextStyle(color: Colors.blueGrey),
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_16),
        SizedBox(
          width: double.infinity,
          child: AuthCommon.buildPrimaryButton(
            text: 'تسجيل الدخول',
            onPressed: isLoading ? null : _login,
          ),
        ),
        if (isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: LinearProgressIndicator(),
          ),
        SizedBox(height: Sizes.height_20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                isRegistering = true;
                isOtpSent = false;
              });
            },
            icon: const Icon(Icons.person_add),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
            ),
            label: const Text('إنشاء حساب جديد'),
          ),
        ),
      ],
    );
  }

  @override
  Widget buildFormContainer(BuildContext context) {
    return ResponsiveAuthContainer(
      child: Form(
        key: formKey,
        child: buildScreenContent(context),
      ),
    );
  }

  @override
  Widget buildScreenContent(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: isOtpSent
          ? _buildOtpForm()
          : isRegistering
              ? _buildRegisterForm()
              : _buildLoginForm(),
    );
  }
}
