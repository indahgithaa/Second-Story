import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/review/review_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class ViewReviewScreen extends StatelessWidget {
  const ViewReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReviewController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Penilaian Saya',
            style: TextStyles.primary16Semibold,
          ),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final review = controller.existingReview.value;
          if (review == null) {
            return const Center(child: Text('Penilaian tidak ditemukan'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBookInfoCard(review.bookInfo),
                const SizedBox(height: AppSpacing.s),
                _buildRatingSection(review.rating),
                const SizedBox(height: AppSpacing.s),
                _buildReviewSection(review.review),
                if (review.hasSellerReply) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildSellerReplySection(review),
                ],
                const SizedBox(height: AppSpacing.m),
                _buildTimestamp(review.createdAt),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBookInfoCard(dynamic bookInfo) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.colorBackground,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              image: bookInfo.coverImageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(bookInfo.coverImageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: bookInfo.coverImageUrl == null
                ? const Icon(Icons.book, color: AppColors.colorGrey, size: 24)
                : null,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bookInfo.title,
                  style: TextStyles.dark14Semibold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  FormatterUtil.formatPrice(bookInfo.price),
                  style: TextStyles.primary14Semibold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.store,
                        size: 14, color: AppColors.colorGrey),
                    const SizedBox(width: 4),
                    Text(
                      bookInfo.sellerName,
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSection(int rating) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nilai Produk',
            style: TextStyles.dark14Semibold,
          ),
          const SizedBox(height: AppSpacing.m),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starIndex = index + 1;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Icon(
                    starIndex <= rating ? Icons.star : Icons.star_border,
                    size: 40,
                    color: starIndex <= rating
                        ? AppColors.colorStar
                        : AppColors.colorCoolGrey,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Center(
            child: Text(
              _getRatingLabel(rating),
              style: TextStyles.dark14Medium,
            ),
          ),
        ],
      ),
    );
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat Buruk';
      case 2:
        return 'Buruk';
      case 3:
        return 'Cukup';
      case 4:
        return 'Baik';
      case 5:
        return 'Sangat Baik';
      default:
        return '';
    }
  }

  Widget _buildReviewSection(String review) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ulasan',
            style: TextStyles.dark14Semibold,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            review,
            style: TextStyles.dark14Regular.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerReplySection(dynamic review) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Text(
                  'Balasan Penjual',
                  style: TextStyles.primary12Semibold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            review.sellerReply ?? '',
            style: TextStyles.dark14Regular.copyWith(height: 1.5),
          ),
          if (review.sellerReplyAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              FormatterUtil.formatDate(review.sellerReplyAt!),
              style: TextStyles.grey10Regular,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimestamp(DateTime createdAt) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Text(
        'Dinilai pada ${FormatterUtil.formatDate(createdAt)}',
        style: TextStyles.grey12Regular,
      ),
    );
  }
}
