import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/image_util.dart';

class BookImageCarousel extends StatelessWidget {
  final List<dynamic> images;
  final String? fallbackCoverUrl;
  final RxInt currentImageIndex;
  final ValueChanged<int> onPageChanged;

  const BookImageCarousel({
    super.key,
    required this.images,
    this.fallbackCoverUrl,
    required this.currentImageIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final displayImages = images.isNotEmpty
        ? images
        : [
            {
              'url': fallbackCoverUrl ??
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
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final image = displayImages[index];
              String imageUrl;
              if (image is Map) {
                imageUrl = (image as Map<String, dynamic>)['url'] ?? '';
              } else if (image is String) {
                imageUrl = image;
              } else {
                try {
                  imageUrl = image.imageUrl;
                } catch (_) {
                  imageUrl = '';
                }
              }

              return ImageUtil.buildNetworkImage(
                imageUrl,
                fit: BoxFit.contain,
                errorWidget: Container(
                  color: AppColors.colorLightGrey,
                  child: const Center(
                    child: Icon(Icons.broken_image,
                        size: 64, color: AppColors.colorGrey),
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
                        '${currentImageIndex.value + 1}/${displayImages.length}',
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
