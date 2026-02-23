import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/book/book_detail_controller.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';
import '../../../styles/text_styles.dart';
import '../../../utils/image_util.dart';

class BookDetailImageCarousel extends StatelessWidget {
  final BookDetailController controller;
  final dynamic book;

  const BookDetailImageCarousel({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final images = book.images ?? [];
    final displayImages = images.isNotEmpty
      ? images
      : [{'url': book.coverImageUrl ?? 'https://via.placeholder.com/600x800/E0E0E0/808080?text=No+Image'}];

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
                ? displayImages[index]['url']
                : displayImages[index].imageUrl;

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
