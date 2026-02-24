import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:second_story/components/card/custom_book_card.dart';
import 'package:second_story/components/input/custom_search_bar.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/home_carousel.dart';
import 'widgets/home_genre_tabs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final homeController = Get.put(HomeController(), permanent: true);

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
            child: HomeCarousel(homeController: homeController),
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
                  child: HomeGenreTabs(homeController: homeController),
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

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.colorTransparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }
}
