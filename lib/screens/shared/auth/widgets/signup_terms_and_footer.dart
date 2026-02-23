import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/components/button/custom_social_auth_button.dart';
import 'package:second_story/resources/constants/app_constants.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class SignupTermsAndFooter extends StatelessWidget {
  final bool agreedToTerms;
  final ValueChanged<bool?> onTermsChanged;
  final bool isFormValid;
  final VoidCallback onSignup;

  const SignupTermsAndFooter({
    super.key,
    required this.agreedToTerms,
    required this.onTermsChanged,
    required this.isFormValid,
    required this.onSignup,
  });

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: agreedToTerms,
                onChanged: onTermsChanged,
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
          onPressed: (!isFormValid || !agreedToTerms || authController.isLoading.value)
              ? null
              : onSignup,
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
          onPressed: () {},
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
    );
  }
}
