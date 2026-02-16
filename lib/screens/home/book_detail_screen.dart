import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';

import '../../components/input/custom_search_bar.dart';
import '../../controllers/product/product_detail_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/book_util.dart';
import '../../utils/formatter_util.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductDetailController());
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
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
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          _buildNotes(book),
                        ],
                        const SizedBox(height: 100), // Space for bottom bar
                      ],
                    ),
                  ),
                ],
              ),
              _buildBottomBar(controller, book),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAppBar(ProductDetailController controller) {
    return SliverAppBar(
      backgroundColor: Colors.white,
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
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(24),
          child: Icon(Icons.more_vert, color: AppColors.colorPrimary, size: 24),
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

  Widget _buildImageCarousel(ProductDetailController controller, book) {
    final images = book.images ?? [];
    final displayImages = images.isNotEmpty 
      ? images 
      : [{'url': book.coverImageUrl ?? 'https://via.placeholder.com/600x800/E0E0E0/808080?text=No+Image'}];

    return Container(
      height: 400,
      color: Colors.white,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: displayImages.length,
            onPageChanged: controller.onImageChanged,
            itemBuilder: (context, index) {
              final imageUrl = displayImages[index] is Map 
                ? displayImages[index]['url'] 
                : displayImages[index].imageUrl;
              
              return Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.colorLightGrey,
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 64, color: AppColors.colorGrey),
                    ),
                  );
                },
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
                    color: Colors.black54,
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
    final conditionColor = BookUtil.getConditionColor(book.conditionLevel);
    
    return Container(
      color: Colors.white,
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
                Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: conditionColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: conditionColor),
            ),
            child: Text(
              book.conditionLabel,
              style: TextStyle(
                fontSize: FontSize.s10,
                color: conditionColor,
                fontWeight: FontWeight.bold,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ),
            const SizedBox(width: AppSpacing.s),
           Text(
              book.title,
              style: TextStyles.dark16Semibold,
            ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSellerInfo(ProductDetailController controller, book) {
    final seller = book.sellerInfo;
    if (seller == null) return const SizedBox();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
            child: Text(
              seller.fullname[0].toUpperCase(),
              style: TextStyles.primary16Semibold,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seller.fullname,
                  style: TextStyles.dark14Medium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (seller.isTrustedSeller) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 10,
                              color: Color(0xFF4CAF50),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              seller.verificationLabel,
                              style: const TextStyle(
                                fontSize: 8,
                                color: Color(0xFF4CAF50),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                    ],
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: AppColors.colorStar,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      seller.trustScore.toStringAsFixed(1),
                      style: TextStyles.dark12Medium,
                    ),
                  ],
                ),
                if (seller.location != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    seller.location!,
                    style: TextStyles.grey12Regular,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          OutlinedButton(
            onPressed: controller.navigateToSellerProfile,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              side: const BorderSide(color: AppColors.colorPrimary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Kunjungi',
              style: TextStyles.primary12Regular.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecifications(book) {
    return Container(
      color: Colors.white,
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
          if (book.genre != null) _buildSpecRow('Genre', book.genre!),
          _buildSpecRow('Status', book.status),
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
      color: Colors.white,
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

  Widget _buildBottomBar(ProductDetailController controller, book) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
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
                  color: controller.isInWishlist.value ? Colors.red : AppColors.colorPrimary,
                ),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: IconButton(
                icon: Icon(
                  controller.isInWishlist.value ? Icons.favorite : Icons.favorite_border,
                  size: 20,
                ),
                color: controller.isInWishlist.value ? Colors.red : AppColors.colorPrimary,
                onPressed: controller.isAddingToWishlist.value
                    ? null
                    : controller.toggleWishlist,
                padding: EdgeInsets.zero,
              ),
            )),
            const SizedBox(width: AppSpacing.s),
            // Buy now button
            Expanded(
              child: ElevatedButton(
                onPressed: controller.buyNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: Text(
                  'Pesan Sekarang',
                  style: TextStyles.white14Bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
