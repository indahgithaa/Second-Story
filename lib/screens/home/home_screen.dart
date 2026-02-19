import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../components/card/custom_book_card.dart';
import '../../components/input/custom_search_bar.dart';
import '../../controllers/home/home_controller.dart';
import '../../routes/app_routes.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/image_util.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Obx(() => _buildBody()),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.colorPrimary,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -20,
                  right: -20,
                  child: Image.asset(
                    'assets/images/decorative_circle.png',
                    width: 120,
                    height: 120,
                  ),

                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CustomSearchBar(
                              hintText: 'Cari judul atau penulis...',
                              onTap: () {
                                Get.toNamed(AppRoutes.search);
                              },
                              enabled: false,
                            ),
                          ),
                          SizedBox(width: AppSpacing.s),
                          Material(
                            color: AppColors.colorTransparent,
                            child: InkWell(
                              onTap: () {},
                              child: const Icon(
                                Icons.favorite_border,
                                color: AppColors.colorWhite,
                                size: 28,
                              ),
                            ),
                          ),
                          SizedBox(width: AppSpacing.s),
                          Material(
                            color: AppColors.colorTransparent,
                            child: InkWell(
                              onTap: () {},
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: AppColors.colorWhite,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: _buildCarousel(),
          ),
        ),

        SliverToBoxAdapter(
          child: Container(
            color: AppColors.colorWhite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.m,
                    AppSpacing.m,
                    AppSpacing.m,
                    AppSpacing.s,
                  ),
                  child: Text(
                    'Rekomendasi Untukmu',
                    style: TextStyles.dark16Semibold.copyWith(
                      fontSize: FontSize.s20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: AppSpacing.s,
                  ),
                  child: _buildGenreTabs(),
                ),
                homeController.isLoadingBooks.value
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: CircularProgressIndicator(
                            color: AppColors.colorPrimary,
                          ),
                        ),
                      )
                    : homeController.bookList.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.book_outlined,
                                    size: 64,
                                    color: AppColors.colorGrey.withOpacity(0.3),
                                  ),
                                  const SizedBox(height: AppSpacing.m),
                                  Text(
                                    'Belum ada buku',
                                    style: TextStyles.grey16Medium,
                                  ),
                                  const SizedBox(height: AppSpacing.s),
                                ],
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(AppSpacing.m),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.65,
                                crossAxisSpacing: AppSpacing.m,
                                mainAxisSpacing: AppSpacing.m,
                              ),
                              itemCount: homeController.bookList.length,
                              itemBuilder: (context, index) {
                                return CustomBookCard(
                                  book: homeController.bookList[index],
                                  onTap: () => homeController.onBookTapped(
                                    homeController.bookList[index],
                                  ),
                                );
                              },
                            ),
                          ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCarousel() {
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

  Widget _buildGenreTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: homeController.genreList.map((genre) {
          final isSelected = homeController.selectedGenre.value == genre;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: InkWell(
              onTap: () => homeController.onGenreSelected(genre),
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.colorPrimary
                      : AppColors.colorWhite,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.colorPrimary
                        : AppColors.colorLightGrey,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Text(
                  genre,
                  style: TextStyles.dark16Regular.copyWith(
                    fontSize: FontSize.s14,
                    color: isSelected
                        ? AppColors.colorWhite
                        : AppColors.colorDark,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.colorTransparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }
}
