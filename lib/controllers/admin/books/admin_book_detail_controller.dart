import 'package:get/get.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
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
      
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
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
      
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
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
      
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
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
      
      
      await loadBookDetail(showLoading: false);
    } catch (e) {
    }

    isLoading.value = false;
  }
}
