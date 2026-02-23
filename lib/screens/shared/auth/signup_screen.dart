import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:second_story/components/input/custom_text_field.dart';
import 'package:second_story/components/input/custom_password_field.dart';
import 'package:second_story/resources/constants/app_constants.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'widgets/signup_terms_and_footer.dart';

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
  bool _isFormValid = false;
  Timer? _debounceTimer;
  
  String? _usernameError;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_updateFormValidity);
    _emailController.addListener(_updateFormValidity);
    _passwordController.addListener(_updateFormValidity);
  }

  void _updateFormValidity() {
    final valid = _usernameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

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
    
    if (username.contains(' ')) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
      });
      return;
    }

    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
      });
      return;
    }

    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(username)) {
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
      
      if (authController.errorMessage.value.isNotEmpty) {
        final error = authController.errorMessage.value.toLowerCase();
        setState(() {
          if (error.contains('username')) {
            _usernameError = authController.errorMessage.value;
          } else if (error.contains('email')) {
            _emailError = 'Email sudah terdaftar';
          } else if (error.contains('password') || error.contains('lemah')) {
            _passwordError = authController.errorMessage.value;
          } else {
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
                        if (value.contains(' ')) {
                          return 'Username tidak boleh mengandung spasi';
                        }
                        if (value.length < 3) {
                          return 'Username minimal 3 karakter';
                        }
                        if (value.length > 20) {
                          return 'Username maksimal 20 karakter';
                        }
                        if (!RegExp(r'^[a-zA-Z]').hasMatch(value)) {
                          return 'Username harus diawali huruf';
                        }
                        if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(value)) {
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
                    SignupTermsAndFooter(
                      agreedToTerms: _agreedToTerms,
                      onTermsChanged: (value) {
                        setState(() {
                          _agreedToTerms = value ?? false;
                        });
                      },
                      isFormValid: _isFormValid,
                      onSignup: _handleSignup,
                    ),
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
