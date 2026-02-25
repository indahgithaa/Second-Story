import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';

class HomeCarousel extends StatelessWidget {
  final HomeController homeController;

  const HomeCarousel({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (homeController.isLoadingCarousels.value) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.colorPrimary,
          ),
        );
      }

      if (homeController.carouselList.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        children: [
          _DynamicCarousel(homeController: homeController),
          const SizedBox(height: AppSpacing.s),
          _Indicator(homeController: homeController),
        ],
      );
    });
  }
}

class _DynamicCarousel extends StatefulWidget {
  final HomeController homeController;

  const _DynamicCarousel({
    required this.homeController,
  });

  @override
  State<_DynamicCarousel> createState() => _DynamicCarouselState();
}

class _DynamicCarouselState extends State<_DynamicCarousel> {
  double? _aspectRatio;

  @override
  void initState() {
    super.initState();
    _resolveFirstImage();
  }

  void _resolveFirstImage() {
    final firstImage =
        widget.homeController.carouselList.first.imageUrl;

    final image = NetworkImage(firstImage);
    image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener((info, _) {
        final width = info.image.width.toDouble();
        final height = info.image.height.toDouble();

        if (mounted) {
          setState(() {
            _aspectRatio = width / height;
          });
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // default ratio sementara
    final ratio = _aspectRatio ?? (16 / 9);

    return AspectRatio(
      aspectRatio: ratio,
      child: PageView.builder(
        controller: widget.homeController.pageController,
        onPageChanged: widget.homeController.onCarouselPageChanged,
        itemCount: widget.homeController.carouselList.length,
        itemBuilder: (context, index) {
          final carousel =
              widget.homeController.carouselList[index];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(AppRadius.large),
              child: Image.network(
                carousel.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder:
                    (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.colorPrimary,
                    ),
                  );
                },
                errorBuilder:
                    (context, error, stackTrace) {
                  return Container(
                    color:
                        AppColors.colorLightGrey,
                    child: const Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 48,
                        color:
                            AppColors.colorGrey,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  final HomeController homeController;

  const _Indicator({
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: List.generate(
            homeController.carouselList.length,
            (index) => AnimatedContainer(
              duration:
                  const Duration(milliseconds: 300),
              width: index ==
                      homeController
                          .currentCarouselPage.value
                  ? 24
                  : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(
                  horizontal: 4),
              decoration: BoxDecoration(
                color: index ==
                        homeController
                            .currentCarouselPage.value
                    ? AppColors.colorPrimary
                    : AppColors.colorLightGrey,
                borderRadius:
                    BorderRadius.circular(4),
              ),
            ),
          ),
        ));
  }
}