import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_settings_item.dart';
import 'widgets/admin_settings_logout_button.dart';
import 'widgets/admin_settings_profile_card.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.colorBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSettingsProfileCard(authController: authController),
              const SizedBox(height: AppSpacing.m),
              _buildSettingsSection(
                title: 'Pengaturan Akun',
                items: [
                  AdminSettingsItem(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    subtitle: 'Ubah informasi profil',
                    onTap: () {
                      
                    },
                  ),
                  AdminSettingsItem(
                    icon: Icons.lock_outline,
                    title: 'Ubah Password',
                    subtitle: 'Ganti password akun',
                    onTap: () {
                      
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              _buildSettingsSection(
                title: 'Pengaturan Aplikasi',
                items: [
                  AdminSettingsItem(
                    icon: Icons.notifications_outlined,
                    title: 'Notifikasi',
                    subtitle: 'Atur preferensi notifikasi',
                    onTap: () {
                      
                    },
                  ),
                  AdminSettingsItem(
                    icon: Icons.language_outlined,
                    title: 'Bahasa',
                    subtitle: 'Indonesia',
                    onTap: () {
                    
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              _buildSettingsSection(
                title: 'Lainnya',
                items: [
                  AdminSettingsItem(
                    icon: Icons.help_outline,
                    title: 'Bantuan & Dukungan',
                    subtitle: 'Panduan dan FAQ',
                    onTap: () {
                      
                    },
                  ),
                  AdminSettingsItem(
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    subtitle: 'Versi 1.0.0',
                    onTap: () {
                     
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              AdminSettingsLogoutButton(authController: authController),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection({
    required String title,
    required List<AdminSettingsItem> items,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.s),
            child: Text(
              title,
              style: TextStyles.dark16Bold,
            ),
          ),
          Container(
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
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i < items.length - 1)
                    const Divider(
                      height: 1,
                      indent: 60,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
