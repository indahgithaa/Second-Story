import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';

import '../../components/badge/condition_badge.dart';
import '../../components/card/seller_info_card.dart';
import '../../components/input/custom_search_bar.dart';
import '../../controllers/book/book_detail_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';
import '../../utils/image_util.dart';
import '../../services/report/model/report_model.dart';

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
                  _buildAppBar(controller),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildImageCarousel(controller, book),
                        _buildPriceTitleCondition(book),
                        _buildSectionDivider(),
                        _buildSellerInfo(controller, book),
                        _buildSectionDivider(),
                        _buildSpecifications(book),
                        if ((book.description ?? book.notes) != null && (book.description ?? book.notes)!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          _buildDescription(book),
                        ],
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          _buildNotes(book),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
              if (!controller.isViewOnly)
                _buildBottomBar(controller, book),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAppBar(BookDetailController controller) {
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
      title: CustomSearchBar(
        hintText: 'Cari judul atau penulis...',
        onTap: () => Get.toNamed(AppRoutes.search),
        enabled: false,
      ),
      actions: [
        SizedBox(width: AppSpacing.m),
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(24),
          child: Icon(Icons.share, color: AppColors.colorPrimary, size: 24),
        ),
        const SizedBox(width: AppSpacing.m),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: AppColors.colorPrimary, size: 24),
          onSelected: (value) {
            if (value == 'report') {
              final book = controller.book.value;
              if (book != null) {
                final bookInfo = ReportBookInfo(
                  bookId: book.id,
                  title: book.title,
                  price: book.price,
                  coverImageUrl: book.coverImageUrl,
                  sellerName: book.sellerInfo?.fullname ?? 'Penjual',
                  sellerId: book.sellerId,
                );
                Get.toNamed(AppRoutes.reportBook, arguments: bookInfo);
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem<String>(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, size: 20, color: AppColors.colorRed),
                  SizedBox(width: 8),
                  Text('Laporkan'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: AppSpacing.s),
      ],
    );
  }

  Widget _buildSectionDivider() {
    return Container(
      height: 8,
      color: AppColors.colorBackground,
    );
  }

  Widget _buildImageCarousel(BookDetailController controller, book) {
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

  Widget _buildPriceTitleCondition(book) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            FormatterUtil.formatPrice(book.price),
            style: const TextStyle(
              fontSize: FontSize.s18,
              color: AppColors.colorPrimary,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              ConditionBadge(
                conditionLevel: book.conditionLevel,
                label: book.conditionLabel,
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  book.title,
                  style: TextStyles.dark16Semibold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSellerInfo(BookDetailController controller, book) {
    final seller = book.sellerInfo;
    if (seller == null) return const SizedBox();

    return Column(
      children: [
        Container(
          color: AppColors.colorWhite,
          width: double.infinity,
          padding: const EdgeInsets.only(
            top: AppSpacing.m,
            left: AppSpacing.m,
            right: AppSpacing.m,
          ),
          child: Text('Informasi Penjual', style: TextStyles.dark14Medium),
        ),
        SellerInfoCard(
          seller: seller,
          onVisitTap: controller.navigateToSellerProfile,
          showVisitButton: true,
        ),
      ],
    );
  }

  Widget _buildSpecifications(book) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spesifikasi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.m),
          _buildSpecRow('Penulis', book.author),
          if (book.bookType != null) _buildSpecRow('Kategori', book.bookType!),
          if (book.genre != null) _buildSpecRow('Genre', book.genre!),
          if (book.pages != null && book.pages! > 0)
            _buildSpecRow('Jumlah Halaman', '${book.pages!} halaman'),
        ],
      ),
    );
  }

  Widget _buildDescription(book) {
    final description = book.description ?? book.notes;
    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            description,
            style: TextStyles.dark12Regular.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyles.grey12Regular,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.dark12Medium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotes(book) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.notes!,
            style: const TextStyle(
              fontSize: FontSize.s12,
              color: AppColors.colorDark,
              height: 1.5,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BookDetailController controller, book) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.colorPrimary),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: IconButton(
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                color: AppColors.colorPrimary,
                onPressed: controller.openChat,
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Obx(() => Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.isInWishlist.value ? AppColors.colorRed : AppColors.colorPrimary,
                ),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: IconButton(
                icon: Icon(
                  controller.isInWishlist.value ? Icons.favorite : Icons.favorite_border,
                  size: 20,
                ),
                color: controller.isInWishlist.value ? AppColors.colorRed : AppColors.colorPrimary,
                onPressed: controller.isAddingToWishlist.value
                    ? null
                    : controller.toggleWishlist,
                padding: EdgeInsets.zero,
              ),
            )),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Obx(() {
                final isOrdered = controller.book.value?.isOrdered ?? false;
                return ElevatedButton(
                  onPressed: isOrdered ? null : controller.buyNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOrdered ? AppColors.colorGrey : AppColors.colorPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                    disabledBackgroundColor: AppColors.colorGrey,
                  ),
                  child: Text(
                    isOrdered ? 'Sudah Dipesan' : 'Pesan Sekarang',
                    style: TextStyles.white14Bold,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
