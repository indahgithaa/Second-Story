import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/order/order_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

void showConfirmReceivedDialog(String orderId, OrderController controller) {
  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.colorGreen,
              size: 48,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Terima Pesanan?',
              style: TextStyles.dark18Semibold,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Pastikan pesanan sudah diterima dengan baik',
              style: TextStyles.grey14Regular,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorGrey,
                      side: const BorderSide(color: AppColors.colorLightGrey),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Belum', style: TextStyles.grey14Regular),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      controller.confirmReceived(orderId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorGreen,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Ya, Terima', style: TextStyles.white14SemiBold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void showCancelOrderDialog(String orderId, OrderController controller) {
  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.colorOrange,
              size: 48,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Batalkan Pesanan?',
              style: TextStyles.dark18Semibold,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Pesanan yang dibatalkan tidak dapat dikembalikan',
              style: TextStyles.grey14Regular,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorGrey,
                      side: const BorderSide(color: AppColors.colorLightGrey),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Tidak', style: TextStyles.grey14Regular),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      controller.cancelOrder(orderId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorRed,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Ya, Batalkan', style: TextStyles.white14SemiBold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
