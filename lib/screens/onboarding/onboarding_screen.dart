import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../styles/app_colors.dart';
import '../../styles/text_styles.dart';
import '../../components/button/custom_primary_button.dart';
import '../../routes/app_routes.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 40),
              Expanded(
                child: Center(
                      child: Image.asset(
                        'assets/images/reading_girl.png',
                        width: MediaQuery.of(context).size.width * 0.8,
                      ),
                ),
              ),
              Column(
                children: [
                  Text(
                    'Temukan Buku Favoritmu dengan Harga Terjangkau.',
                    textAlign: TextAlign.left,
                    style: TextStyles.white40ExtraBold.copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Jelajahi ribuan buku bekas berkualitas dari sesama pecinta buku yang tepercaya.',
                    textAlign: TextAlign.left,
                    style: TextStyles.white16Regular.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  CustomButtonPrimary(
                    text: 'Daftar',
                    backgroundColor: AppColors.colorSecondary,
                    onPressed: () {
                      Get.toNamed(AppRoutes.signup);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: TextStyles.white14Regular,
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRoutes.login);
                        },
                        child: Text('Masuk', style: TextStyles.white14Bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}