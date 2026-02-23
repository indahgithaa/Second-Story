import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/checkout/checkout_controller.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';
import '../../../styles/text_styles.dart';
import '../../../utils/formatter_util.dart';

class CheckoutShippingSection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutShippingSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final shipping = controller.selectedShipping.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => controller.navigateToShippingOptions(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Opsi Pengiriman',
                    style: TextStyles.dark14Regular,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: TextStyles.grey12Regular,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
                    ],
                  ),
                ],
              ),
            ),
            if (shipping != null) ...[
              const SizedBox(height: AppSpacing.m),
              Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorBlueLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          shipping.courierName,
                          style: TextStyles.dark14Semibold,
                        ),
                        Text(
                          FormatterUtil.formatPrice(shipping.price),
                          style: TextStyles.dark14Semibold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      shipping.serviceName,
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
