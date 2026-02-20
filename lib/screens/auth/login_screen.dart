import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/auth_controller.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/response/auth/auth_failed_response_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/auth/phone_number_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final AuthController authController = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool isRegistering = false;
  bool isOtpSent = false;
  bool isPasswordVisible = false;

  String? errorMessage;
  String? nameError;
  String? phoneError;
  String? passwordError;

  void _showErrorSnackBar(String? message) {
    if (message == null || message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        await authController.loginWithPhone(
          passwordController.text.trim(),
        );
      } catch (e) {
        setState(() => errorMessage = e.toString());
        _showErrorSnackBar(errorMessage);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        nameError = null;
        phoneError = null;
        passwordError = null;
      });
      try {
        final response = await authController.signUpWithPhone(
          phoneNumberController.text.trim(),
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
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      try {
        final response = await authController.verifyOtp(
          phoneNumberController.text.trim(),
          otpController.text.trim(),
        );
        if (response is AuthFailedResponseModel) {
          setState(() => phoneError = response.data.mobileNumber);
        } else {
          // Possibly navigate to next screen or mark user as verified.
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        body: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.3,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF73AEF5), Color(0xFF61A4F1)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Placeholder for a logo if you want
                      Container(
                        width: Sizes.size_80,
                        height: Sizes.size_80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white24,
                        ),
                        child: Icon(
                          Icons.store,
                          size: Sizes.iconSize_50,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: Sizes.height_10),
                      Text(
                        'مرحبا بكم في محلي',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Sizes.textSize_22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.25,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_16,
                      vertical: Sizes.paddingAll_20,
                    ),
                    margin:
                        EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                              opacity: animation, child: child);
                        },
                        child: _buildFormContent(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    // If OTP is sent, show the OTP field
    if (isOtpSent) {
      return Column(
        key: const ValueKey('otpState'),
        children: [
          _buildPhoneNumberField(),
          SizedBox(height: Sizes.height_16),
          TextFormField(
            controller: otpController,
            decoration: InputDecoration(
              labelText: 'رمز التحقق',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 1.0),
                borderRadius:
                    BorderRadius.all(Radius.circular(Sizes.radius_10)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.blue, width: 2.0),
                borderRadius:
                    BorderRadius.all(Radius.circular(Sizes.radius_10)),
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
          _buildPrimaryButton(
            text: 'تحقق من رمز التحقق',
            onPressed: _verifyOtp,
          ),
        ],
      );
    }

    if (isRegistering) {
      return Column(
        key: const ValueKey('registerState'),
        children: [
          _buildPhoneNumberField(),
          SizedBox(height: Sizes.height_16),
          TextFormField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'الاسم',
              errorText: nameError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 1.0),
                borderRadius:
                    BorderRadius.all(Radius.circular(Sizes.radius_10)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.blue, width: 2.0),
                borderRadius:
                    BorderRadius.all(Radius.circular(Sizes.radius_10)),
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
          if (isLoading)
            const CircularProgressIndicator()
          else
            _buildPrimaryButton(
              text: 'إنشاء حساب',
              onPressed: _signUp,
            ),
          SizedBox(height: Sizes.height_20),
          TextButton(
            onPressed: () {
              setState(() {
                isRegistering = false;
                isOtpSent = false;
              });
            },
            child: const Text('لديك حساب بالفعل؟ تسجيل الدخول'),
          ),
        ],
      );
    }

    return Column(
      key: const ValueKey('loginState'),
      children: [
        _buildPhoneNumberField(),
        SizedBox(height: Sizes.height_16),
        _buildPasswordField(),
        SizedBox(height: Sizes.height_8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              router.go('/reset-password');
            },
            child: const Text(
              'نسيت كلمة المرور؟',
              style: TextStyle(color: Colors.blueGrey),
            ),
          ),
        ),
        SizedBox(height: Sizes.height_8),
        if (isLoading)
          const CircularProgressIndicator()
        else
          _buildPrimaryButton(
            text: 'تسجيل الدخول',
            onPressed: _login,
          ),
        SizedBox(height: Sizes.height_20),
        ElevatedButton(
          onPressed: () {
            setState(() {
              isRegistering = true;
              isOtpSent = false;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_35),
          ),
          child: const Text('إنشاء حساب جديد'),
        ),
      ],
    );
  }

  Widget _buildPhoneNumberField() {
    return CustomPhoneNumberField(
      authController: authController,
      changeCountryCode: (code) {
        authController.countryCode = code;
      },
      errorText: phoneError,
    );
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

  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_35),
      ),
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
