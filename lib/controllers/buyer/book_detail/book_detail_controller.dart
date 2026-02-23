import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/shared/book/book_repository.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/buyer/favorite/favorite_repository.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class BookDetailController extends GetxController {
  final BookRepository _bookRepository = locator<BookRepository>();
  final FavoriteRepository _favoriteRepository = locator<FavoriteRepository>();
  final AuthController _authController = Get.find<AuthController>();

  final RxBool isLoading = true.obs;
  final RxBool isAddingToWishlist = false.obs;
  final RxBool isInWishlist = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<BookModel?> book = Rx<BookModel?>(null);
  final RxInt currentImageIndex = 0.obs;
  bool isViewOnly = false;

  @override
  void onInit() {
    super.onInit();
    String? bookId;
    if (Get.arguments is String) {
      bookId = Get.arguments as String;
    } else if (Get.arguments is Map) {
      bookId = Get.arguments['bookId'] as String?;
      isViewOnly = Get.arguments['viewOnly'] as bool? ?? false;
    }
    if (bookId != null) {
      loadBookDetail(bookId);
    }
  }

  Future<void> loadBookDetail(String bookId) async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _bookRepository.getBookById(bookId);

    result.fold(
      (error) {
        errorMessage.value = error.message;
        isLoading.value = false;
      },
      (bookData) {
        book.value = bookData;
        isLoading.value = false;
        checkWishlistStatus(bookId);
      },
    );
  }

  Future<void> checkWishlistStatus(String bookId) async {
    final result = await _favoriteRepository.isFavorite(bookId);
    result.fold(
      (error) => isInWishlist.value = false,
      (isFav) => isInWishlist.value = isFav,
    );
  }

  Future<void> toggleWishlist() async {
    if (book.value == null) return;

    if (!_authController.requireAuth()) {
      return;
    }

    isAddingToWishlist.value = true;

    if (isInWishlist.value) {
      final result = await _favoriteRepository.removeFavorite(book.value!.id);
      result.fold(
        (error) => Get.snackbar('Error', error.message),
        (_) {
          isInWishlist.value = false;
          Get.snackbar('Berhasil', 'Buku dihapus dari favorit',
              snackPosition: SnackPosition.BOTTOM);
        },
      );
    } else {
      final result = await _favoriteRepository.addFavorite(book.value!.id);
      result.fold(
        (error) => Get.snackbar('Error', error.message),
        (_) {
          isInWishlist.value = true;
          Get.snackbar('Berhasil', 'Buku ditambahkan ke favorit',
              snackPosition: SnackPosition.BOTTOM);
        },
      );
    }

    isAddingToWishlist.value = false;
  }

  void onImageChanged(int index) {
    currentImageIndex.value = index;
  }

  void navigateToSellerProfile() {
    if (book.value?.sellerInfo != null) {
      print('Navigate to seller profile: ${book.value!.sellerInfo!.id}');
    }
  }

  void openChat() {
    if (book.value == null) return;

    if (!_authController.requireAuth()) {
      return;
    }

    print('Open chat with seller: ${book.value!.sellerId}');
  }

  void buyNow() {
    if (book.value == null) return;

    if (!_authController.requireAuth()) {
      return;
    }

    Get.toNamed(AppRoutes.checkout, arguments: book.value);
  }

  void shareBook() {
    if (book.value == null) return;

    print('Share book: ${book.value!.id}');
  }
}
