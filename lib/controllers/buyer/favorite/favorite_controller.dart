import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/favorite/favorite_repository.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class FavoriteController extends GetxController {
  final FavoriteRepository _favoriteRepository = locator<FavoriteRepository>();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<BookModel> favoriteBooks = <BookModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    if (!_authController.isAuthenticated.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    final result = await _favoriteRepository.getFavoriteBooks();

    result.fold(
      (error) {
        errorMessage.value = error.message;
        isLoading.value = false;
      },
      (books) {
        favoriteBooks.value = books;
        isLoading.value = false;
      },
    );
  }

  Future<bool> isFavorite(String bookId) async {
    final result = await _favoriteRepository.isFavorite(bookId);
    return result.fold(
      (error) => false,
      (isFav) => isFav,
    );
  }

  Future<void> toggleFavorite(String bookId) async {
    if (!_authController.requireAuth()) return;

    final result = await _favoriteRepository.isFavorite(bookId);
    result.fold(
      (error) => Get.snackbar('Error', error.message),
      (isFav) async {
        if (isFav) {
          await _removeFavorite(bookId);
        } else {
          await _addFavorite(bookId);
        }
      },
    );
  }

  Future<void> _addFavorite(String bookId) async {
    final result = await _favoriteRepository.addFavorite(bookId);
    result.fold(
      (error) => Get.snackbar('Error', error.message),
      (_) {
        Get.snackbar('Berhasil', 'Buku ditambahkan ke favorit',
            snackPosition: SnackPosition.BOTTOM);
        loadFavorites();
      },
    );
  }

  Future<void> _removeFavorite(String bookId) async {
    final result = await _favoriteRepository.removeFavorite(bookId);
    result.fold(
      (error) => Get.snackbar('Error', error.message),
      (_) {
        favoriteBooks.removeWhere((book) => book.id == bookId);
        Get.snackbar('Berhasil', 'Buku dihapus dari favorit',
            snackPosition: SnackPosition.BOTTOM);
      },
    );
  }

  Future<void> removeFavoriteFromList(String bookId) async {
    await _removeFavorite(bookId);
  }
}
