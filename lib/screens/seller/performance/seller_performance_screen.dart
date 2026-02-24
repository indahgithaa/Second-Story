import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/review/seller_review_controller.dart';
import 'package:second_story/components/dialog/confirmation_dialog.dart';
import 'package:second_story/services/buyer/review/model/review_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class SellerPerformanceScreen extends StatelessWidget {
  const SellerPerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerReviewController());

    return DefaultTabController(
      length: 2,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
              icon:
                  const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Performa Toko',
              style: TextStyles.primary16Semibold,
            ),
            centerTitle: false,
            bottom: const TabBar(
              labelColor: AppColors.colorPrimary,
              unselectedLabelColor: AppColors.colorGrey,
              indicatorColor: AppColors.colorPrimary,
              indicatorWeight: 3,
              tabs: [
                Tab(text: 'Penilaian Pembeli'),
                Tab(text: 'Penjualan'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _ReviewsTab(controller: controller),
              _ComingSoonTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final SellerReviewController controller;

  const _ReviewsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.colorGrey),
              const SizedBox(height: AppSpacing.m),
              Text(controller.errorMessage.value,
                  style: TextStyles.grey14Regular),
            ],
          ),
        );
      }

      if (controller.reviews.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.rate_review_outlined,
                  size: 64, color: AppColors.colorCoolGrey.withOpacity(0.5)),
              const SizedBox(height: AppSpacing.m),
              Text('Belum Ada Penilaian', style: TextStyles.dark16Semibold),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Penilaian dari pembeli akan muncul di sini',
                style: TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshReviews,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          children: [
            _buildRatingSummary(),
            const SizedBox(height: AppSpacing.s),
            ...controller.reviews
                .map((review) => _ReviewCard(
                      review: review,
                      controller: controller,
                    ))
                .toList(),
          ],
        ),
      );
    });
  }

  Widget _buildRatingSummary() {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                controller.averageRating.toStringAsFixed(1),
                style: TextStyles.dark24Bold,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < controller.averageRating.round()
                        ? Icons.star
                        : Icons.star_border,
                    size: 16,
                    color: AppColors.colorStar,
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${controller.totalReviews} penilaian',
                style: TextStyles.grey12Regular,
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.l),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final star = 5 - index;
                final count = controller.getCountByRating(star);
                final percentage = controller.totalReviews > 0
                    ? count / controller.totalReviews
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('$star', style: TextStyles.dark12Regular),
                      const SizedBox(width: 4),
                      const Icon(Icons.star,
                          size: 12, color: AppColors.colorStar),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppRadius.small),
                          child: LinearProgressIndicator(
                            value: percentage,
                            backgroundColor:
                                AppColors.colorLightGrey.withOpacity(0.5),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.colorStar),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 24,
                        child: Text(
                          '$count',
                          style: TextStyles.grey12Regular,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final SellerReviewController controller;

  const _ReviewCard({
    required this.review,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Buyer info & rating
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
                  child: Text(
                    review.userName.isNotEmpty
                        ? review.userName[0].toUpperCase()
                        : 'U',
                    style: TextStyles.primary14Semibold,
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.userName,
                          style: TextStyles.dark14Semibold),
                      const SizedBox(height: 2),
                      Text(
                        FormatterUtil.formatDate(review.createdAt),
                        style: TextStyles.grey10Regular,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating
                          ? Icons.star
                          : Icons.star_border,
                      size: 16,
                      color: AppColors.colorStar,
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),

            // Book info
            Row(
              children: [
                Container(
                  width: 40,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.colorBackground,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    image: review.bookInfo.coverImageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(
                                review.bookInfo.coverImageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: review.bookInfo.coverImageUrl == null
                      ? const Icon(Icons.book,
                          color: AppColors.colorGrey, size: 18)
                      : null,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.bookInfo.title,
                        style: TextStyles.dark12Medium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        FormatterUtil.formatPrice(review.bookInfo.price),
                        style: TextStyles.primary12Semibold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),

            // Review text
            Text(
              review.review,
              style: TextStyles.dark14Regular.copyWith(height: 1.5),
            ),

            // Seller reply
            if (review.hasSellerReply) ...[
              const SizedBox(height: AppSpacing.m),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(
                    color: AppColors.colorPrimary.withOpacity(0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.store,
                            size: 14, color: AppColors.colorPrimary),
                        const SizedBox(width: 4),
                        Text('Balasan Penjual',
                            style: TextStyles.primary12Semibold),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      review.sellerReply!,
                      style: TextStyles.dark12Regular.copyWith(height: 1.5),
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
              ),
            ],

            // Reply button for seller
            if (!review.hasSellerReply) ...[
              const SizedBox(height: AppSpacing.m),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showReplyDialog(context),
                  icon: const Icon(Icons.reply, size: 16),
                  label: const Text('Balas Penilaian'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.colorPrimary,
                    side: const BorderSide(color: AppColors.colorPrimary),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showReplyDialog(BuildContext context) {
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.colorWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          title: Text('Balas Penilaian', style: TextStyles.primary16Semibold),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Anda hanya dapat mengirim satu balasan untuk setiap penilaian. Balasan tidak dapat diubah atau dihapus setelah dikirim.',
                style: TextStyles.grey12Regular,
              ),
              const SizedBox(height: AppSpacing.m),
              TextField(
                controller: textController,
                maxLines: 4,
                maxLength: 300,
                decoration: InputDecoration(
                  hintText: 'Tulis balasan Anda...',
                  hintStyle: TextStyles.coolGrey14Regular,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppRadius.medium),
                    borderSide:
                        const BorderSide(color: AppColors.colorLightGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppRadius.medium),
                    borderSide:
                        const BorderSide(color: AppColors.colorPrimary),
                  ),
                ),
                style: TextStyles.dark14Regular,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyles.grey14Regular),
            ),
            ElevatedButton(
              onPressed: () {
                final text = textController.text.trim();
                if (text.isEmpty) return;

                Navigator.of(context).pop();

                // Show final confirmation
                showConfirmationDialog(
                  title: 'Kirim Balasan?',
                  message:
                      'Anda tidak dapat mengubah atau menghapus balasan ini setelah dikirim. Pastikan balasan yang Anda tulis sudah sesuai.',
                  confirmText: 'Kirim',
                  cancelText: 'Batal',
                  confirmColor: AppColors.colorPrimary,
                  onConfirm: (_) {
                    controller.replyToReview(review.id, text);
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.colorPrimary,
                foregroundColor: AppColors.colorWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.s,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: Text('Kirim', style: TextStyles.white14Bold),
            ),
          ],
        );
      },
    );
  }
}

class _ComingSoonTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction,
              size: 64, color: AppColors.colorCoolGrey.withOpacity(0.5)),
          const SizedBox(height: AppSpacing.m),
          Text('Segera Hadir', style: TextStyles.dark16Semibold),
          const SizedBox(height: AppSpacing.s),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              'Fitur ini akan segera hadir. Tunggu update selanjutnya!',
              style: TextStyles.grey14Regular,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
