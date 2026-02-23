import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ProfileActivitySection extends StatelessWidget {
  final ProfileController profileController;
  final AuthController authController;

  const ProfileActivitySection({
    super.key,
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
              'Aktivitas Saya',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: _buildActivityCard(
                    icon: Icons.favorite_border,
                    title: 'Favorit Saya',
                    onTap: () => profileController.navigateToFavorites(),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: _buildActivityCard(
                    icon: Icons.rate_review_outlined,
                    title: 'Ulasan Saya',
                    onTap: () => profileController.navigateToReviews(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: _buildActivityCard(
                    icon: Icons.report_outlined,
                    title: 'Laporan Saya',
                    onTap: () => Get.toNamed(AppRoutes.myReports),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        if (authController.isAuthenticated.value) {
          onTap();
        } else {
          authController.requireAuth();
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.colorBackground,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.colorPrimary,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.s),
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
    );
  }
}
