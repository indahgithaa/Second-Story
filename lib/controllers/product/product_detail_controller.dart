import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/book/book_repository.dart';
import '../../services/book/model/book_model.dart';

class ProductDetailController extends GetxController {
  final BookRepository _bookRepository = locator<BookRepository>();
  
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  Rx<BookModel?> book = Rx<BookModel?>(null);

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
      },
    );
  }
}
