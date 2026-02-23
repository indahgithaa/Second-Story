import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AdminSettingsLogoutButton extends StatelessWidget {
  final AuthController authController;

  const AdminSettingsLogoutButton({
    super.key,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: InkWell(
        onTap: () {
          Get.dialog(
            AlertDialog(
              title: const Text('Logout'),
              content: const Text('Apakah Anda yakin ingin keluar?'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () {
                    Get.back();
                    authController.signOut();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.colorRed,
                  ),
                  child: const Text('Logout'),
                ),
              ],
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: AppColors.colorWhite,
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [
              BoxShadow(
                color: AppColors.colorBlack.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.colorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: const Icon(
                  Icons.logout,
                  color: AppColors.colorRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logout',
                      style: TextStyles.dark14Semibold.copyWith(
                        color: AppColors.colorRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keluar dari akun admin',
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.colorGrey,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
