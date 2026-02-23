import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/checkout/checkout_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';
import '../../../styles/text_styles.dart';

class CheckoutAddressSection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutAddressSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final address = controller.shippingAddress.value;

      return InkWell(
        onTap: () => Get.toNamed(AppRoutes.addressSelection),
        child: Container(
          color: AppColors.colorWhite,
          padding: const EdgeInsets.all(AppSpacing.m),
          child: address == null
              ? Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.colorPrimary),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        'Tambahkan alamat pengiriman',
                        style: TextStyles.dark14Regular,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: AppColors.colorPrimary, size: 20),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address.recipientName,
                                style: TextStyles.dark14Semibold,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '(${address.phoneNumber})',
                                style: TextStyles.coolGrey12Regular,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.fullAddress,
                            style: TextStyles.grey12Regular,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey),
                  ],
                ),
        ),
      );
    });
  }
}
