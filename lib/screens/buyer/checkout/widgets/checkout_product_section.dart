import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/badge/seller_badge.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class CheckoutProductSection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutProductSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final item = controller.checkoutItem.value;
      if (item == null) return const SizedBox.shrink();

      final book = item.book;
      final seller = book.sellerInfo;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (seller != null) ...[
              Row(
                children: [
                  SellerBadge(verificationLevel: seller.sellerVerificationLevel),
                  const SizedBox(width: AppSpacing.s),
                  Text(
                    seller.fullname,
                    style: TextStyles.dark14Semibold,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  child: Image.network(
                    book.coverImageUrl ?? '',
                    width: 100,
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 110,
                        color: AppColors.colorLightGrey,
                        child: const Icon(Icons.book, color: AppColors.colorGrey),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: TextStyles.dark14Semibold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        FormatterUtil.formatPrice(book.price),
                        style: TextStyles.primary18Semibold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
