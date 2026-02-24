import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/review/model/review_model.dart';
import 'package:second_story/services/buyer/review/review_repository.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class ReviewController extends GetxController {
  final ReviewRepository reviewRepository = locator();

  final Rx<int> selectedRating = 0.obs;
  final RxString reviewText = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final Rx<ReviewModel?> existingReview = Rx<ReviewModel?>(null);

  // Arguments passed from order card
  String? orderId;
  ReviewBookInfo? bookInfo;
  bool viewOnly = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      orderId = args['orderId'] as String?;
      viewOnly = args['viewOnly'] as bool? ?? false;

      if (args['bookInfo'] is ReviewBookInfo) {
        bookInfo = args['bookInfo'] as ReviewBookInfo;
      } else if (args['bookInfo'] is Map) {
        bookInfo = ReviewBookInfo.fromJson(
          Map<String, dynamic>.from(args['bookInfo'] as Map),
        );
      }

      if (viewOnly && orderId != null) {
        loadExistingReview(orderId!);
      }
    }
  }

  Future<void> loadExistingReview(String orderId) async {
    isLoading.value = true;
    final result = await reviewRepository.getReviewByOrderId(orderId);
    result.fold(
      (error) => errorMessage.value = error.message,
      (review) {
        if (review != null) {
          existingReview.value = review;
          selectedRating.value = review.rating;
          reviewText.value = review.review;
        }
      },
    );
    isLoading.value = false;
  }

  Future<bool> submitReview() async {
    if (selectedRating.value == 0) {
      Get.snackbar('Peringatan', 'Silakan pilih rating terlebih dahulu');
      return false;
    }

    if (reviewText.value.trim().isEmpty) {
      Get.snackbar('Peringatan', 'Silakan tulis ulasan terlebih dahulu');
      return false;
    }

    if (orderId == null || bookInfo == null) {
      Get.snackbar('Error', 'Data pesanan tidak lengkap');
      return false;
    }

    isSubmitting.value = true;

    try {
      final authController = Get.find<AuthController>();
      final userName =
          authController.currentUser.value?.username ?? 'Pembeli';

      final result = await reviewRepository.createReview(
        orderId: orderId!,
        bookInfo: bookInfo!,
        rating: selectedRating.value,
        review: reviewText.value.trim(),
        userName: userName,
      );

      bool success = false;
      result.fold(
        (error) {
          Get.snackbar('Gagal', error.message);
          success = false;
        },
        (review) {
          existingReview.value = review;
          success = true;
        },
      );

      return success;
    } finally {
      isSubmitting.value = false;
    }
  }

  void setRating(int rating) {
    if (!viewOnly) {
      selectedRating.value = rating;
    }
  }

  void setReviewText(String text) {
    if (!viewOnly) {
      reviewText.value = text;
    }
  }

  bool get canSubmit =>
      selectedRating.value > 0 && reviewText.value.trim().isNotEmpty;
}
