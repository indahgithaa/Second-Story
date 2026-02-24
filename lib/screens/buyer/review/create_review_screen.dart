import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/review/review_controller.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/components/dialog/confirmation_dialog.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class CreateReviewScreen extends StatelessWidget {
  const CreateReviewScreen({super.key});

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
            'Beri Penilaian',
            style: TextStyles.primary16Semibold,
          ),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBookInfoCard(controller),
              const SizedBox(height: AppSpacing.s),
              _buildRatingSection(controller),
              const SizedBox(height: AppSpacing.s),
              _buildReviewSection(controller),
            ],
          ),
        ),
        bottomNavigationBar: _buildSubmitButton(controller),
      ),
    );
  }

  Widget _buildBookInfoCard(ReviewController controller) {
    final book = controller.bookInfo;
    if (book == null) return const SizedBox.shrink();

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
              image: book.coverImageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(book.coverImageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: book.coverImageUrl == null
                ? const Icon(Icons.book, color: AppColors.colorGrey, size: 24)
                : null,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: TextStyles.dark14Semibold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  FormatterUtil.formatPrice(book.price),
                  style: TextStyles.primary14Semibold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.store,
                        size: 14, color: AppColors.colorGrey),
                    const SizedBox(width: 4),
                    Text(
                      book.sellerName,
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

  Widget _buildRatingSection(ReviewController controller) {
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
          const SizedBox(height: AppSpacing.s),
          Text(
            'Berikan rating untuk produk ini',
            style: TextStyles.grey12Regular,
          ),
          const SizedBox(height: AppSpacing.m),
          Center(
            child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starIndex = index + 1;
                    return GestureDetector(
                      onTap: () => controller.setRating(starIndex),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs),
                        child: Icon(
                          starIndex <= controller.selectedRating.value
                              ? Icons.star
                              : Icons.star_border,
                          size: 40,
                          color: starIndex <= controller.selectedRating.value
                              ? AppColors.colorStar
                              : AppColors.colorCoolGrey,
                        ),
                      ),
                    );
                  }),
                )),
          ),
          const SizedBox(height: AppSpacing.s),
          Obx(() => Center(
                child: Text(
                  _getRatingLabel(controller.selectedRating.value),
                  style: TextStyles.dark14Medium.copyWith(
                    color: controller.selectedRating.value > 0
                        ? AppColors.colorDark
                        : AppColors.colorCoolGrey,
                  ),
                ),
              )),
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
        return 'Ketuk bintang untuk memberi nilai';
    }
  }

  Widget _buildReviewSection(ReviewController controller) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tulis Ulasan',
            style: TextStyles.dark14Semibold,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            'Ceritakan pengalamanmu dengan produk ini',
            style: TextStyles.grey12Regular,
          ),
          const SizedBox(height: AppSpacing.m),
          TextField(
            onChanged: controller.setReviewText,
            maxLines: 5,
            maxLength: 500,
            decoration: InputDecoration(
              hintText:
                  'Bagikan pengalamanmu tentang kualitas buku, kesesuaian deskripsi, dan pelayanan penjual...',
              hintStyle: TextStyles.coolGrey14Regular,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorPrimary),
              ),
              contentPadding: const EdgeInsets.all(AppSpacing.m),
            ),
            style: TextStyles.dark14Regular,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(ReviewController controller) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: const BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Obx(() => CustomButtonPrimary(
              text: 'Kirim Penilaian',
              isLoading: controller.isSubmitting.value,
              onPressed: controller.isSubmitting.value
                  ? null
                  : () {
                      showConfirmationDialog(
                        title: 'Kirim Penilaian?',
                        message:
                            'Anda tidak dapat mengubah atau menghapus penilaian ini setelah dikirim. Pastikan ulasan dan rating yang Anda berikan sudah sesuai.',
                        confirmText: 'Kirim',
                        cancelText: 'Batal',
                        confirmColor: AppColors.colorPrimary,
                        onConfirm: (_) async {
                          final success = await controller.submitReview();
                          if (success) {
                            Get.back(result: true);
                            Get.snackbar(
                              'Berhasil',
                              'Penilaian berhasil dikirim',
                              backgroundColor: AppColors.colorGreen,
                              colorText: AppColors.colorWhite,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                      );
                    },
            )),
      ),
    );
  }
}
