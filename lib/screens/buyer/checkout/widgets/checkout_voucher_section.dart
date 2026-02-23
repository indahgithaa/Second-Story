import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class CheckoutVoucherSection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutVoucherSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final voucher = controller.appliedVoucher.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: InkWell(
          onTap: () {
            Get.toNamed(AppRoutes.voucher);
          },
          child: Row(
            children: [
              Text(
                'Voucher',
                style: TextStyles.dark14Regular,
              ),
              const SizedBox(width: AppSpacing.m),
              if (voucher != null) ...[
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.colorPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: Text(
                          voucher.code,
                          style: TextStyles.primary12Semibold,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else
                const Spacer(),
              if (voucher == null)
                Text(
                  'Gunakan/Masukkan Kode',
                  style: TextStyles.grey12Regular,
                ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
            ],
          ),
        ),
      );
    });
  }
}
