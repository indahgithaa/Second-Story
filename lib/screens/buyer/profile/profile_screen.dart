import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_balance_section.dart';
import 'widgets/profile_activity_section.dart';
import 'widgets/profile_help_logout_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileController = Get.put(ProfileController());
  final authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Obx(() => _buildBody()),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final isAuthenticated = authController.isAuthenticated.value;
    final authUser = authController.currentUser.value;

    return SingleChildScrollView(
      child: Column(
        children: [
          ProfileHeader(
            isAuthenticated: isAuthenticated,
            authUser: authUser,
            profileController: profileController,
            authController: authController,
          ),
          const SizedBox(height: AppSpacing.s),
          ProfileBalanceSection(
            isAuthenticated: isAuthenticated,
            profileController: profileController,
            authController: authController,
          ),
          const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) ProfileVerificationSection(authController: authController),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) ProfileActivitySection(
            profileController: profileController,
            authController: authController,
          ),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          ProfileHelpSection(profileController: profileController),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) ProfileLogoutButton(authController: authController),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.colorTransparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }
}
