import 'package:flutter/material.dart';
import 'package:second_story/controllers/seller/dashboard/seller_dashboard_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerDashboardMenu extends StatelessWidget {
  final SellerDashboardController controller;

  const SellerDashboardMenu({super.key, required this.controller});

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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMenuItem(
                Icons.inventory,
                'Etalase Buku',
                AppColors.colorPrimary,
                controller.navigateToProducts,
              ),
              _buildMenuItem(
                Icons.account_balance_wallet,
                'Keuangan',
                AppColors.colorOrange,
                controller.navigateToFinance,
              ),
              _buildMenuItem(
                Icons.bar_chart,
                'Performa Toko',
                AppColors.colorRed,
                controller.navigateToPerformance,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            label,
            style: TextStyles.dark12Regular,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
