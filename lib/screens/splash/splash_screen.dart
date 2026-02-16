import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import '../../styles/app_colors.dart';
import '../../styles/text_styles.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Get.offNamed(AppRoutes.onboarding);
    });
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
