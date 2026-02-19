import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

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
                _buildHeader(authController),
                const SizedBox(height: AppSpacing.m),
                _buildAccountSection(authController),
                const SizedBox(height: AppSpacing.s),
                _buildSettingsSection(),
                const SizedBox(height: AppSpacing.s),
                _buildAboutSection(),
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

  Widget _buildHeader(AuthController authController) {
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
            Obx(() => Text(
                  authController.currentUser.value?.email ?? 'admin@secondstory.com',
                  style: TextStyles.white14Regular.copyWith(
                    color: AppColors.colorWhite.withOpacity(0.9),
                  ),
                )),
            const SizedBox(height: AppSpacing.s),
            Container(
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
                    'Super Admin',
                    style: TextStyles.white14Regular.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection(AuthController authController) {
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
            _MenuItem(
              icon: Icons.person_outline,
              title: 'Informasi Profil',
              onTap: () {
                Get.snackbar(
                  'Info',
                  'Fitur ini akan segera tersedia',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            const Divider(height: 24),
            _MenuItem(
              icon: Icons.lock_outline,
              title: 'Ubah Password',
              onTap: () {
                _showChangePasswordDialog();
              },
            ),
            const Divider(height: 24),
            _MenuItem(
              icon: Icons.security_outlined,
              title: 'Keamanan',
              onTap: () {
                Get.snackbar(
                  'Info',
                  'Fitur ini akan segera tersedia',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection() {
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
            _MenuItem(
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
            _MenuItem(
              icon: Icons.dark_mode_outlined,
              title: 'Mode Gelap',
              trailing: Switch(
                value: false,
                onChanged: (value) {
                  Get.snackbar(
                    'Info',
                    'Fitur mode gelap akan segera tersedia',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                activeColor: AppColors.colorPrimary,
              ),
              onTap: null,
            ),
            const Divider(height: 24),
            _MenuItem(
              icon: Icons.language_outlined,
              title: 'Bahasa',
              subtitle: 'Bahasa Indonesia',
              onTap: () {
                Get.snackbar(
                  'Info',
                  'Fitur ini akan segera tersedia',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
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
            _MenuItem(
              icon: Icons.help_outline,
              title: 'Pusat Bantuan',
              onTap: () {
                Get.snackbar(
                  'Info',
                  'Fitur ini akan segera tersedia',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            const Divider(height: 24),
            _MenuItem(
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              subtitle: 'Version 1.0.0',
              onTap: () {
                _showAboutDialog();
              },
            ),
            const Divider(height: 24),
            _MenuItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () {
                Get.snackbar(
                  'Info',
                  'Fitur ini akan segera tersedia',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ],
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
          onPressed: () => _showLogoutDialog(authController),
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

  void _showLogoutDialog(AuthController authController) {
    Get.dialog(
      AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              authController.signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorRed,
              foregroundColor: AppColors.colorWhite,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Ubah Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password Lama',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password Baru',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Password',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text != confirmPasswordController.text) {
                Get.snackbar('Error', 'Password tidak cocok');
                return;
              }
              Get.back();
              Get.snackbar('Success', 'Password berhasil diubah');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              foregroundColor: AppColors.colorWhite,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Tentang Aplikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.menu_book,
                size: 64,
                color: AppColors.colorPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            const Center(
              child: Text(
                'Second Story',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyles.grey14Regular,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Platform jual beli buku bekas yang memudahkan pembaca untuk menemukan buku impian dengan harga terjangkau.',
              style: TextStyles.dark14Regular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _MenuItem({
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
