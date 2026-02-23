import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AdminProfileHeader extends StatelessWidget {
  final AuthController authController;

  const AdminProfileHeader({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.s),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.colorWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.colorBlack.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.admin_panel_settings,
                size: 40,
                color: AppColors.colorPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Administrator',
              style: TextStyles.white20Bold,
            ),
            const SizedBox(height: 4),
            Obx(() {
              final user = authController.currentUser.value;
              return Text(
                user?.email ?? 'admin@secondstory.com',
                style: TextStyles.white14Regular.copyWith(
                  color: AppColors.colorWhite.withOpacity(0.9),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.s),
            Obx(() {
              final user = authController.currentUser.value;
              if (user == null) return const SizedBox.shrink();
              String roleLabel = 'Admin';
              if (user.isSuperAdmin) {
                roleLabel = 'Super Admin';
              } else if (user.isAdmin) {
                roleLabel = 'Admin';
              }
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                decoration: BoxDecoration(
                  color: AppColors.colorWhite.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified,
                      color: AppColors.colorWhite,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      roleLabel,
                      style: TextStyles.white14Regular.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
