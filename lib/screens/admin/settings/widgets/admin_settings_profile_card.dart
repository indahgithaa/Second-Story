import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AdminSettingsProfileCard extends StatelessWidget {
  final AuthController authController;

  const AdminSettingsProfileCard({
    super.key,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Obx(() {
          final user = authController.currentUser.value;
          return Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.colorWhite,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (user?.username ?? 'A')[0].toUpperCase(),
                    style: TextStyles.dark24Bold.copyWith(
                      color: AppColors.colorPrimary,
                      fontSize: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.username ?? 'Admin',
                      style: TextStyles.white16Bold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'admin@secondstory.com',
                      style: TextStyles.white14Regular.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
