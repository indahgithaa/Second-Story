import 'package:flutter/material.dart';
import 'package:second_story/controllers/seller/orders/seller_order_controller.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerOrderActionButtons extends StatelessWidget {
  final OrderModel order;
  final SellerOrderController controller;

  const SellerOrderActionButtons({
    super.key,
    required this.order,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (order.status == OrderStatus.ordered) {
      return Row(
        children: [
          OutlinedButton(
            onPressed: () => controller.rejectOrder(order.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Tolak', style: TextStyles.dark14Semibold.copyWith(color: AppColors.colorRed)),
          ),
          const SizedBox(width: AppSpacing.s),
          ElevatedButton(
            onPressed: () => controller.confirmOrder(order.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Konfirmasi', style: TextStyles.white14SemiBold),
          ),
        ],
      );
    }

    String buttonText;
    VoidCallback onPressed;
    bool isPrimary = false;

    switch (order.status) {
      case OrderStatus.packing:
        buttonText = 'Atur Pengiriman';
        onPressed = () => controller.arrangeShipping(order.id);
        isPrimary = true;
        break;

      case OrderStatus.shipped:
        buttonText = 'Hubungi Pembeli';
        onPressed = () => controller.contactBuyer(order.id);
        break;

      case OrderStatus.completed:
      case OrderStatus.cancelled:
        buttonText = 'Periksa Rincian';
        onPressed = () => controller.checkDetails(order.id);
        break;

      default:
        buttonText = 'Periksa Rincian';
        onPressed = () => controller.checkDetails(order.id);
        break;
    }

    if (isPrimary) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.colorPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.s,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        child: Text(buttonText, style: TextStyles.white14SemiBold),
      );
    } else {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.colorPrimary,
          side: const BorderSide(color: AppColors.colorPrimary),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.s,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        child: Text(buttonText, style: TextStyles.primary14Semibold),
      );
    }
  }
}
