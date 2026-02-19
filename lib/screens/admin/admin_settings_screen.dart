import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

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
              _buildProfileCard(authController),
              const SizedBox(height: AppSpacing.m),
              _buildSettingsSection(
                title: 'Pengaturan Akun',
                items: [
                  _SettingsItem(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    subtitle: 'Ubah informasi profil',
                    onTap: () {
                      
                    },
                  ),
                  _SettingsItem(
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
                  _SettingsItem(
                    icon: Icons.notifications_outlined,
                    title: 'Notifikasi',
                    subtitle: 'Atur preferensi notifikasi',
                    onTap: () {
                      
                    },
                  ),
                  _SettingsItem(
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
                  _SettingsItem(
                    icon: Icons.help_outline,
                    title: 'Bantuan & Dukungan',
                    subtitle: 'Panduan dan FAQ',
                    onTap: () {
                      
                    },
                  ),
                  _SettingsItem(
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    subtitle: 'Versi 1.0.0',
                    onTap: () {
                     
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              _buildLogoutButton(authController),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(AuthController authController) {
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

  Widget _buildSettingsSection({
    required String title,
    required List<_SettingsItem> items,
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

  Widget _buildLogoutButton(AuthController authController) {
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

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.colorPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                icon,
                color: AppColors.colorPrimary,
                size: 24,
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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
    );
  }
}
