import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/components/verification/verification_banner.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ProfileBalanceSection extends StatelessWidget {
  final bool isAuthenticated;
  final ProfileController profileController;
  final AuthController authController;

  const ProfileBalanceSection({
    super.key,
    required this.isAuthenticated,
    required this.profileController,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Keuangan',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            InkWell(
              onTap: () {
                if (isAuthenticated) {
                  profileController.navigateToBalanceDetail();
                } else {
                  authController.requireAuth();
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/wallet.png',
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Saya',
                            style: TextStyles.dark14Regular,
                          ),
                          const SizedBox(height: 4),
                          Obx(() {
                            final balance = profileController.userBalance.value;
                            return Text(
                              isAuthenticated
                                  ? 'Rp ${balance.toStringAsFixed(0)}'
                                  : 'Masuk untuk melihat saldo',
                              style: isAuthenticated
                                  ? TextStyles.primary16Medium
                                  : TextStyles.coolGrey12Regular,
                            );
                          }),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.colorGrey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileVerificationSection extends StatelessWidget {
  final AuthController authController;

  const ProfileVerificationSection({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    final authUser = authController.currentUser.value;
    if (authUser == null) return const SizedBox.shrink();

    if (!authUser.emailVerified) {
      return VerificationBanner(
        message: 'Verifikasi Email dan Lengkapi Profil untuk meningkatkan keamanan akun.',
        onTap: () {
          Get.toNamed(AppRoutes.emailVerification)?.then((_) {
            authController.refreshUserData();
          });
        },
      );
    }

    if (!authUser.isProfileComplete) {
      return VerificationBanner(
        message: 'Lengkapi Profil untuk meningkatkan keamanan akun.',
        onTap: () {
          Get.toNamed(AppRoutes.editProfile)?.then((_) {
            authController.refreshUserData();
          });
        },
      );
    }

    return const SizedBox.shrink();
  }
}
