import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/favorite/favorite_controller.dart';
import 'package:second_story/components/card/custom_book_card.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavoriteController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Favorit Saya', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppColors.colorGrey),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    controller.errorMessage.value,
                    style: TextStyles.dark16Regular,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  ElevatedButton(
                    onPressed: controller.loadFavorites,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                    ),
                    child: Text('Coba Lagi', style: TextStyles.white14Bold),
                  ),
                ],
              ),
            );
          }

          if (controller.favoriteBooks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: AppColors.colorGrey.withOpacity(0.4),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'Belum ada buku favorit',
                    style: TextStyles.dark16Semibold,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    'Tambahkan buku ke favorit dengan\nmenekan ikon ❤️ di halaman detail buku',
                    style: TextStyles.grey14Regular,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadFavorites,
            child: GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.m),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.55,
                crossAxisSpacing: AppSpacing.s,
                mainAxisSpacing: AppSpacing.s,
              ),
              itemCount: controller.favoriteBooks.length,
              itemBuilder: (context, index) {
                final book = controller.favoriteBooks[index];
                return Stack(
                  children: [
                    CustomBookCard(
                      book: book,
                      onTap: () {
                        Get.toNamed(AppRoutes.bookDetail, arguments: book.id)
                            ?.then((_) => controller.loadFavorites());
                      },
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => _showRemoveDialog(context, controller, book.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.colorWhite.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.colorBlack.withOpacity(0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: AppColors.colorRed,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        }),
      ),
    );
  }

  void _showRemoveDialog(
      BuildContext context, FavoriteController controller, String bookId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Favorit', style: TextStyles.dark16Semibold),
        content: Text(
          'Apakah kamu yakin ingin menghapus buku ini dari favorit?',
          style: TextStyles.dark14Regular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal', style: TextStyles.grey14Regular),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.removeFavoriteFromList(bookId);
            },
            child: Text('Hapus',
                style: TextStyles.dark14Regular
                    .copyWith(color: AppColors.colorRed)),
          ),
        ],
      ),
    );
  }
}
