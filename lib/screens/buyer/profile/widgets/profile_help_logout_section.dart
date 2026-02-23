import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ProfileHelpSection extends StatelessWidget {
  final ProfileController profileController;

  const ProfileHelpSection({super.key, required this.profileController});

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
              'Bantuan',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            _buildHelpItem(
              icon: Icons.help_outline,
              title: 'Panduan Aplikasi',
              onTap: () => profileController.navigateToGuide(),
              showDivider: true,
            ),
            _buildHelpItem(
              icon: Icons.headset_mic_outlined,
              title: 'Laporkan Masalah',
              onTap: () => Get.toNamed(AppRoutes.reportIssue),
              showDivider: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.colorDark,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyles.dark14Regular,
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
        if (showDivider)
          Container(
            height: 1,
            color: AppColors.colorBackground,
          ),
      ],
    );
  }
}

class ProfileLogoutButton extends StatelessWidget {
  final AuthController authController;

  const ProfileLogoutButton({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Konfirmasi Keluar'),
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
                      child: const Text('Keluar', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.m,
              ),
            ),
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
