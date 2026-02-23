import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

void showAdminLogoutDialog(AuthController authController) {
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

void showAdminChangePasswordDialog() {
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
              return;
            }
            Get.back();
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

void showAdminAboutDialog() {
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
