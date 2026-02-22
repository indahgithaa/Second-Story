import 'package:get/get.dart';
import 'package:second_story/services/book/model/book_model.dart';
import 'book_management_controller.dart';

class AdminBookDetailController extends GetxController {
  final String bookId;

  AdminBookDetailController({required this.bookId});

  final Rx<BookModel?> book = Rx<BookModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt currentImageIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadBookDetail();
  }

  Future<void> loadBookDetail({bool showLoading = true}) async {
    if (showLoading) {
      isLoading.value = true;
    }
    errorMessage.value = '';

    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bookController = Get.find<BookManagementController>();
      final foundBook = bookController.books.firstWhere(
        (b) => b.id == bookId,
      );
      book.value = foundBook;
    } catch (e) {
      errorMessage.value = 'Book not found';
    }

    if (showLoading) {
      isLoading.value = false;
    }
  }

  void onImageChanged(int index) {
    currentImageIndex.value = index;
  }

  Future<void> approveBook() async {
    if (book.value == null) return;

    isLoading.value = true;
    
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bookController = Get.find<BookManagementController>();
      await bookController.approveBook(bookId);
      
      Get.snackbar(
        'Berhasil',
        'Buku berhasil disetujui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menyetujui buku',
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    isLoading.value = false;
  }

  Future<void> rejectBook(String reason) async {
    if (book.value == null) return;

    isLoading.value = true;
    
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bookController = Get.find<BookManagementController>();
      await bookController.rejectBook(bookId, reason);
      
      Get.snackbar(
        'Berhasil',
        'Buku telah ditolak',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menolak buku',
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    isLoading.value = false;
  }

  Future<void> cancelApproval() async {
    if (book.value == null) return;

    isLoading.value = true;
    
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bookController = Get.find<BookManagementController>();
      await bookController.cancelApproval(bookId);
      
      Get.snackbar(
        'Berhasil',
        'Persetujuan buku dibatalkan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal membatalkan persetujuan',
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    isLoading.value = false;
  }

  Future<void> cancelRejection() async {
    if (book.value == null) return;

    isLoading.value = true;
    
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bookController = Get.find<BookManagementController>();
      await bookController.cancelRejection(bookId);
      
      Get.snackbar(
        'Berhasil',
        'Penolakan buku dibatalkan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal membatalkan penolakan',
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    isLoading.value = false;
  }
}
