import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/dashboard/seller_dashboard_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerDashboardOrderStatus extends StatelessWidget {
  final SellerDashboardController controller;

  const SellerDashboardOrderStatus({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Status Pesanan',
                style: TextStyles.dark16SemiBold,
              ),
              InkWell(
                onTap: controller.navigateToOrderHistory,
                child: Row(
                  children: [
                    Text(
                      'Riwayat Penjualan',
                      style: TextStyles.grey14Regular,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),

          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusCard(
                controller.needsConfirmationCount.value,
                'Perlu\nDikonfirmasi',
                controller.navigateToNeedsConfirmation,
              ),
              _buildStatusCard(
                controller.needsShipmentCount.value,
                'Perlu\nDikirim',
                controller.navigateToNeedsShipment,
              ),
              _buildStatusCard(
                controller.cancelledCount.value,
                'Dibatalkan',
                controller.navigateToCancelled,
              ),
              _buildStatusCard(
                controller.needsReviewReplyCount.value,
                'Penilaian Perlu\nDibalas',
                controller.navigateToNeedsReviewReply,
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildStatusCard(int count, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s, horizontal: AppSpacing.xs),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyles.dark24Bold.copyWith(
                color: count == 0 ? AppColors.colorGrey : AppColors.colorPrimary,
                fontSize: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 32,
              child: Text(
                label,
                style: TextStyles.grey12Regular,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
