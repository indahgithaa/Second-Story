import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:second_story/routes/app_routes.dart';
import '../../components/input/custom_text_field.dart';
import '../../components/input/custom_password_field.dart';
import '../../components/button/custom_primary_button.dart';
import '../../components/button/custom_social_auth_button.dart';
import '../../resources/constants/app_constants.dart';
import '../../styles/app_colors.dart';
import '../../styles/text_styles.dart';
import '../../controllers/auth/auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final authController = Get.find<AuthController>();
  
  bool _agreedToTerms = false;
  bool _isCheckingUsername = false;
  bool _isUsernameAvailable = false;
  Timer? _debounceTimer;
  
  String? _usernameError;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _checkUsernameAvailability(String username) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    
    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      final isAvailable = await authController.checkUsernameAvailability(username);
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = isAvailable;
      });
    });
  }

  void _handleSignup() async {
    // Clear previous errors
    setState(() {
      _usernameError = null;
      _emailError = null;
      _passwordError = null;
    });
    
    if (_formKey.currentState!.validate() && _agreedToTerms) {
      await authController.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        username: _usernameController.text.trim().toLowerCase(),
      );
      
      // Check for errors after sign up attempt
      if (authController.errorMessage.value.isNotEmpty) {
        final error = authController.errorMessage.value.toLowerCase();
        setState(() {
          if (error.contains('username')) {
            _usernameError = authController.errorMessage.value;
          } else if (error.contains('email')) {
            _emailError = authController.errorMessage.value;
          } else if (error.contains('password') || error.contains('lemah')) {
            _passwordError = authController.errorMessage.value;
          } else {
            // Generic error - show in password field
            _passwordError = authController.errorMessage.value;
          }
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
                        'Buat Akun',
                        style: TextStyles.primary28Bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Daftar untuk mulai cari buku favoritmu.',
                        style: TextStyles.grey16Regular,
                      ),
                    ),
                    const SizedBox(height: 40),
                    CustomTextField(
                      label: 'Username',
                      hint: 'Masukkan username',
                      controller: _usernameController,
                      keyboardType: TextInputType.text,
                      prefixIcon: const Icon(Icons.alternate_email),
                      suffixIcon: _isCheckingUsername
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: Padding(
                                padding: EdgeInsets.all(12.0),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : _usernameController.text.length >= 3
                              ? Icon(
                                  _isUsernameAvailable ? Icons.check_circle : Icons.cancel,
                                  color: _isUsernameAvailable ? Colors.green : Colors.red,
                                )
                              : null,
                      onChanged: _checkUsernameAvailability,
                      validator: (value) {
                        if (_usernameError != null) {
                          return _usernameError;
                        }
                        if (value == null || value.isEmpty) {
                          return 'Username tidak boleh kosong';
                        }
                        if (value.length < 3) {
                          return 'Username minimal 3 karakter';
                        }
                        if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
                          return 'Username hanya boleh huruf, angka, dan underscore';
                        }
                        if (!_isUsernameAvailable) {
                          return 'Username sudah digunakan';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            onChanged: (value) {
                              setState(() {
                                _agreedToTerms = value ?? false;
                              });
                            },
                            activeColor: AppColors.colorPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: [
                              Text(
                                'Saya setuju dengan',
                                style: TextStyles.grey14Regular,
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {},
                                child: Text(
                                  'Syarat dan Ketentuan',
                                  style: TextStyles.primary14Regular.copyWith(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Obx(() => CustomButtonPrimary(
                      text: AppConstants.ACTION_SIGNUP,
                      onPressed: authController.isLoading.value ? null : _handleSignup,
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
                            'Sudah punya akun? ',
                            style: TextStyles.grey16Regular,
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.offNamed(AppRoutes.login);
                            },
                            child: Text(
                              'Masuk',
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
