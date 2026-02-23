import 'package:flutter/material.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/utils/image_util.dart';

class HomeCarousel extends StatelessWidget {
  final HomeController homeController;

  const HomeCarousel({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    if (homeController.isLoadingCarousels.value) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: AppColors.colorLightGrey,
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.colorPrimary,
          ),
        ),
      );
    }

    if (homeController.carouselList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: homeController.pageController,
            onPageChanged: homeController.onCarouselPageChanged,
            itemCount: homeController.carouselList.length,
            itemBuilder: (context, index) {
              final carousel = homeController.carouselList[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ImageUtil.buildNetworkImage(
                        carousel.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          color: AppColors.colorPrimary.withOpacity(0.3),
                          child: const Center(
                            child: Icon(
                              Icons.image,
                              size: 48,
                              color: AppColors.colorGrey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            homeController.carouselList.length,
            (index) => Container(
              width: index == homeController.currentCarouselPage.value ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: index == homeController.currentCarouselPage.value
                    ? AppColors.colorPrimary
                    : AppColors.colorLightGrey,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
