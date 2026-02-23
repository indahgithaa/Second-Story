import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(const Duration(seconds: 2));
    
    final authController = Get.find<AuthController>();
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (authController.isAuthenticated.value && authController.currentUser.value != null) {
      final user = authController.currentUser.value!;
      print('User logged in: ${user.email}, isAdmin: ${user.isAdmin}, role: ${user.role.value}');
      
      if (user.isAdmin || user.isSuperAdmin) {
        Get.offAllNamed(AppRoutes.adminMain);
      } else {
        Get.offAllNamed(AppRoutes.main);
      }
    } else {
      Get.offNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: AppColors.colorPrimary),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: 'Second ', style: TextStyles.white48Medium),
                  TextSpan(text: 'Story', style: TextStyles.white48ExtraBold),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Temukan buku bekas terjangkau',
              textAlign: TextAlign.center,
              style: TextStyles.white16Regular.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
