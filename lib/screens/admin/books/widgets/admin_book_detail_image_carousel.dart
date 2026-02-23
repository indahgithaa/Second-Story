import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/books/admin_book_detail_controller.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/image_util.dart';

class AdminBookDetailImageCarousel extends StatelessWidget {
  final AdminBookDetailController controller;
  final BookModel book;

  const AdminBookDetailImageCarousel({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final images = book.images ?? [];
    final displayImages = images.isNotEmpty
        ? images
        : [
            {
              'url': book.coverImageUrl ??
                  'https://via.placeholder.com/600x800/E0E0E0/808080?text=No+Image'
            }
          ];

    return Container(
      height: 400,
      color: AppColors.colorWhite,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: displayImages.length,
            onPageChanged: controller.onImageChanged,
            itemBuilder: (context, index) {
              final imageUrl = displayImages[index] is Map
                  ? (displayImages[index] as Map<String, dynamic>)['url']
                  : displayImages[index] as String;

              return ImageUtil.buildNetworkImage(
                imageUrl,
                fit: BoxFit.contain,
                errorWidget: Container(
                  color: AppColors.colorLightGrey,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 64, color: AppColors.colorGrey),
                  ),
                ),
              );
            },
          ),
          if (displayImages.length > 1)
            Positioned(
              bottom: AppSpacing.m,
              left: 0,
              right: 0,
              child: Center(
                child: Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.colorBlack54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${controller.currentImageIndex.value + 1}/${displayImages.length}',
                        style: TextStyles.white14Bold,
                      ),
                    )),
              ),
            ),
        ],
      ),
    );
  }
}
