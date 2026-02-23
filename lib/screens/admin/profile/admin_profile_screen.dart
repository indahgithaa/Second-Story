import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'widgets/admin_profile_dialogs.dart';
import 'widgets/admin_profile_header.dart';
import 'widgets/admin_profile_sections.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                AdminProfileHeader(authController: authController),
                const SizedBox(height: AppSpacing.m),
                AdminProfileAccountSection(authController: authController),
                const SizedBox(height: AppSpacing.s),
                const AdminProfileSettingsSection(),
                const SizedBox(height: AppSpacing.s),
                const AdminProfileAboutSection(),
                const SizedBox(height: AppSpacing.m),
                _buildLogoutButton(authController),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(AuthController authController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => showAdminLogoutDialog(authController),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorRed,
            foregroundColor: AppColors.colorWhite,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
        ),
      ),
    );
  }
}
