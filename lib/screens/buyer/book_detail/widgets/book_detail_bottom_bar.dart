import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/book_detail/book_detail_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class BookDetailBottomBar extends StatelessWidget {
  final BookDetailController controller;
  final dynamic book;

  const BookDetailBottomBar({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.colorPrimary),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: IconButton(
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                color: AppColors.colorPrimary,
                onPressed: controller.openChat,
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Obx(() => Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.isInWishlist.value ? AppColors.colorRed : AppColors.colorPrimary,
                ),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: IconButton(
                icon: Icon(
                  controller.isInWishlist.value ? Icons.favorite : Icons.favorite_border,
                  size: 20,
                ),
                color: controller.isInWishlist.value ? AppColors.colorRed : AppColors.colorPrimary,
                onPressed: controller.isAddingToWishlist.value
                    ? null
                    : controller.toggleWishlist,
                padding: EdgeInsets.zero,
              ),
            )),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Obx(() {
                final isOrdered = controller.book.value?.isOrdered ?? false;
                return ElevatedButton(
                  onPressed: isOrdered ? null : controller.buyNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOrdered ? AppColors.colorGrey : AppColors.colorPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                    disabledBackgroundColor: AppColors.colorGrey,
                  ),
                  child: Text(
                    isOrdered ? 'Sudah Dipesan' : 'Pesan Sekarang',
                    style: TextStyles.white14Bold,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
