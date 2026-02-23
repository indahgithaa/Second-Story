import 'package:flutter/material.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'admin_profile_dialogs.dart';

class AdminProfileAccountSection extends StatelessWidget {
  final AuthController authController;

  const AdminProfileAccountSection({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Akun',
              style: TextStyles.dark16Bold,
            ),
            const SizedBox(height: AppSpacing.m),
            AdminProfileMenuItem(
              icon: Icons.person_outline,
              title: 'Informasi Profil',
              onTap: () {
              },
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.lock_outline,
              title: 'Ubah Password',
              onTap: () {
                showAdminChangePasswordDialog();
              },
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.security_outlined,
              title: 'Keamanan',
              onTap: () {
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AdminProfileSettingsSection extends StatelessWidget {
  const AdminProfileSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan',
              style: TextStyles.dark16Bold,
            ),
            const SizedBox(height: AppSpacing.m),
            AdminProfileMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Notifikasi',
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeColor: AppColors.colorPrimary,
              ),
              onTap: null,
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.dark_mode_outlined,
              title: 'Mode Gelap',
              trailing: Switch(
                value: false,
                onChanged: (value) {
                },
                activeColor: AppColors.colorPrimary,
              ),
              onTap: null,
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.language_outlined,
              title: 'Bahasa',
              subtitle: 'Bahasa Indonesia',
              onTap: () {
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AdminProfileAboutSection extends StatelessWidget {
  const AdminProfileAboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tentang',
              style: TextStyles.dark16Bold,
            ),
            const SizedBox(height: AppSpacing.m),
            AdminProfileMenuItem(
              icon: Icons.help_outline,
              title: 'Pusat Bantuan',
              onTap: () {
              },
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              subtitle: 'Version 1.0.0',
              onTap: () {
                showAdminAboutDialog();
              },
            ),
            const Divider(height: 24),
            AdminProfileMenuItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () {
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AdminProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const AdminProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.colorPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                icon,
                color: AppColors.colorPrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyles.dark14Semibold,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.colorGrey,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}
