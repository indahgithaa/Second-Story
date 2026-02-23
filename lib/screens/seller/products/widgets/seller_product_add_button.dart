import 'package:flutter/material.dart';
import 'package:second_story/controllers/seller/products/seller_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerProductAddButton extends StatelessWidget {
  final SellerProductController controller;

  const SellerProductAddButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: ElevatedButton(
            onPressed: () => controller.addProduct(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text(
              '+ Tambah Buku',
              style: TextStyles.white14SemiBold,
            ),
          ),
        ),
      ),
    );
  }
}
