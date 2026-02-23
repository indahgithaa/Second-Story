import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/books/admin_book_detail_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_book_detail_bottom_bars.dart';
import 'package:second_story/components/carousel/book_image_carousel.dart';
import 'widgets/admin_book_detail_info_sections.dart';

class AdminBookDetailScreen extends StatelessWidget {
  final String bookId;

  const AdminBookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminBookDetailController(bookId: bookId));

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
                  const SizedBox(height: AppSpacing.m),
                  ElevatedButton(
                    onPressed: controller.loadBookDetail,
                    child: const Text('Muat Ulang'),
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
                  _buildAppBar(),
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
                        AdminBookDetailApprovalStatus(book: book),
                        AdminBookDetailPriceTitleCondition(book: book),
                        const SizedBox(height: AppSpacing.s),
                        AdminBookDetailSellerInfo(book: book),
                        const SizedBox(height: AppSpacing.s),
                        AdminBookDetailSpecifications(book: book),
                        if ((book.description ?? book.notes) != null && (book.description ?? book.notes)!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          AdminBookDetailDescription(book: book),
                        ],
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          AdminBookDetailNotes(book: book),
                        ],
                        if (book.rejectionReason != null && book.rejectionReason!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          AdminBookDetailRejectionReason(book: book),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
              if (book.approvalStatus.isPending)
                AdminBookDetailApprovalBar(controller: controller, book: book)
              else if (book.approvalStatus.isApproved)
                AdminBookDetailCancelApprovalBar(controller: controller, book: book)
              else if (book.approvalStatus.isRejected)
                AdminBookDetailCancelRejectionBar(controller: controller, book: book),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.colorWhite,
      elevation: 0,
      pinned: true,
      leadingWidth: 48,
      titleSpacing: 0,
      leading: InkWell(
        onTap: () => Get.back(),
        borderRadius: BorderRadius.circular(24),
        child: const Icon(Icons.arrow_back, color: AppColors.colorPrimary, size: 24),
      ),
      title: Text(
        'Detail Buku',
        style: TextStyles.dark18Semibold,
      ),
      actions: const [
        SizedBox(width: AppSpacing.m),
      ],
    );
  }
}
