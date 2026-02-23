import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/book_detail/book_detail_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/book_detail_app_bar.dart';
import 'widgets/book_detail_bottom_bar.dart';
import 'package:second_story/components/carousel/book_image_carousel.dart';
import 'widgets/book_detail_info_sections.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookDetailController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    controller.errorMessage.value,
                    style: TextStyles.dark16Regular,
                  ),
                ],
              ),
            );
          }

          final book = controller.book.value;
          if (book == null) {
            return const Center(child: Text('Buku tidak ditemukan'));
          }

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  BookDetailAppBar(controller: controller),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BookImageCarousel(
                          images: book.images ?? [],
                          fallbackCoverUrl: book.coverImageUrl,
                          currentImageIndex: controller.currentImageIndex,
                          onPageChanged: controller.onImageChanged,
                        ),
                        BookDetailPriceSection(book: book),
                        _buildSectionDivider(),
                        BookDetailSellerInfo(controller: controller, book: book),
                        _buildSectionDivider(),
                        BookDetailSpecifications(book: book),
                        if ((book.description ?? book.notes) != null && (book.description ?? book.notes)!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          BookDetailDescription(book: book),
                        ],
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          BookDetailNotes(book: book),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
              if (!controller.isViewOnly)
                BookDetailBottomBar(controller: controller, book: book),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Container(
      height: 8,
      color: AppColors.colorBackground,
    );
  }
}
