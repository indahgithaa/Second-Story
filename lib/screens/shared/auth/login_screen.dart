import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/components/input/custom_text_field.dart';
import 'package:second_story/components/input/custom_password_field.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/components/button/custom_social_auth_button.dart';
import 'package:second_story/resources/constants/app_constants.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final authController = Get.find<AuthController>();
  
  String? _emailError;
  String? _passwordError;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateFormValidity);
    _passwordController.addListener(_updateFormValidity);
  }

  void _updateFormValidity() {
    final valid = _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });
    
    if (_formKey.currentState!.validate()) {
      await authController.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (authController.errorMessage.value.isNotEmpty) {
        setState(() {
          _passwordError = 'Password atau email salah.';
        });
        _formKey.currentState!.validate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        'Selamat Datang!',
                        style: TextStyles.primary28Bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Masuk untuk lanjut cari buku favoritmu.',
                        style: TextStyles.grey16Regular,
                      ),
                    ),
                    const SizedBox(height: 40),
                    CustomTextField(
                      label: AppConstants.LABEL_EMAIL,
                      hint: AppConstants.HINT_EMAIL,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: (value) {
                        if (_emailError != null) {
                          return _emailError;
                        }
                        if (value == null || value.isEmpty) {
                          return 'Email tidak boleh kosong';
                        }
                        if (!GetUtils.isEmail(value)) {
                          return 'Email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomPasswordField(
                      label: AppConstants.LABEL_PASSWORD,
                      hint: AppConstants.HINT_PASSWORD,
                      controller: _passwordController,
                      validator: (value) {
                        if (_passwordError != null) {
                          return _passwordError;
                        }
                        if (value == null || value.isEmpty) {
                          return 'Password tidak boleh kosong';
                        }
                        if (value.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {},
                        child: Text(
                          AppConstants.LINK_FORGOT_PASSWORD,
                          style: TextStyles.primary16Semibold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Obx(() => CustomButtonPrimary(
                      text: AppConstants.ACTION_LOGIN,
                      onPressed: (!_isFormValid || authController.isLoading.value)
                          ? null
                          : _handleLogin,
                      isLoading: authController.isLoading.value,
                    )),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.colorLightGrey,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Atau',
                            style: TextStyles.grey16Regular,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.colorLightGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomSecondaryButton(
                      text: AppConstants.ACTION_GOOGLE_LOGIN,
                      onPressed: (){},
                      icon: Image.asset(
                        'assets/images/google.png',
                        width: 24,
                        height: 24,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum punya akun? ',
                            style: TextStyles.grey16Regular,
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.offNamed(AppRoutes.signup);
                            },
                            child: Text(
                              'Daftar',
                              style: TextStyles.primary16Semibold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
