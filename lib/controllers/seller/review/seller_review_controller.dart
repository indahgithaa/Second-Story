import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/review/model/review_model.dart';
import 'package:second_story/services/buyer/review/review_repository.dart';
import 'package:second_story/styles/app_colors.dart';

class SellerReviewController extends GetxController {
  final ReviewRepository reviewRepository = locator();

  final RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isReplying = false.obs;

  String? storeId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      storeId = args['storeId'] as String?;
    } else if (args is String) {
      storeId = args;
    }

    if (storeId != null) {
      loadReviews();
    }
  }

  Future<void> loadReviews() async {
    if (storeId == null) return;

    isLoading.value = true;
    errorMessage.value = '';

    final result = await reviewRepository.getReviewsByStoreId(storeId!);

    result.fold(
      (error) {
        errorMessage.value = error.message;
      },
      (data) {
        reviews.assignAll(data);
      },
    );

    isLoading.value = false;
  }

  Future<void> replyToReview(String reviewId, String reply) async {
    if (reply.trim().isEmpty) {
      Get.snackbar('Peringatan', 'Silakan tulis balasan terlebih dahulu');
      return;
    }

    isReplying.value = true;

    final result = await reviewRepository.replyToReview(
      reviewId: reviewId,
      reply: reply.trim(),
    );

    result.fold(
      (error) {
        Get.snackbar('Gagal', error.message);
      },
      (updatedReview) {
        // Update the review in the list
        final index = reviews.indexWhere((r) => r.id == reviewId);
        if (index != -1) {
          reviews[index] = updatedReview;
        }
        Get.snackbar(
          'Berhasil',
          'Balasan berhasil dikirim',
          backgroundColor: AppColors.colorGreen,
          colorText: AppColors.colorWhite,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );

    isReplying.value = false;
  }

  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  int get totalReviews => reviews.length;

  int getCountByRating(int rating) {
    return reviews.where((r) => r.rating == rating).length;
  }

  Future<void> refreshReviews() async {
    await loadReviews();
  }
}
