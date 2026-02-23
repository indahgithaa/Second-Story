import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class CheckoutPaymentSummarySection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutPaymentSummarySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rincian Pembayaran',
              style: TextStyles.dark14Semibold,
            ),
            const SizedBox(height: AppSpacing.m),
            _buildSummaryRow(
              'Subtotal Pesanan',
              FormatterUtil.formatPrice(controller.subtotalOrder.value),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSummaryRow(
              'Subtotal Pengiriman',
              FormatterUtil.formatPrice(controller.subtotalShipping.value),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSummaryRow(
              'Biaya Layanan',
              FormatterUtil.formatPrice(controller.serviceFee.value),
            ),
            if (controller.discount.value > 0) ...[
              const SizedBox(height: AppSpacing.s),
              _buildSummaryRow(
                'Diskon',
                '- ${FormatterUtil.formatPrice(controller.discount.value)}',
                valueColor: AppColors.colorGreen,
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyles.dark14Regular),
        Text(
          value,
          style: TextStyles.dark14Regular.copyWith(color: valueColor),
        ),
      ],
    );
  }
}
