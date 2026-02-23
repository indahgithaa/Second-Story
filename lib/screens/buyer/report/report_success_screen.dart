import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ReportSuccessScreen extends StatelessWidget {
  const ReportSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.colorGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.colorGreen,
                    size: 64,
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  'Laporan Dikirim',
                  style: TextStyles.dark20Semibold,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  'Terima kasih atas laporan Anda. Tim kami akan segera menindaklanjuti laporan tersebut. Pantau perkembangannya di halaman Saya > Laporan Saya.',
                  style: TextStyles.grey14Regular,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                CustomButtonPrimary(
                  text: 'Laporan Saya',
                  onPressed: () {
                    Get.offAllNamed(AppRoutes.main);
                    Future.delayed(const Duration(milliseconds: 300), () {
                      Get.toNamed(AppRoutes.myReports);
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.m),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => Get.offAllNamed(AppRoutes.main),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorPrimary,
                      side: const BorderSide(color: AppColors.colorPrimary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text('Kembali ke Beranda', style: TextStyles.primary16Semibold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
