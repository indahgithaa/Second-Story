import 'package:get/get.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/admin/dashboard/admin_repository.dart';
import 'package:second_story/screens/admin/books/widgets/admin_books_filter_tabs.dart';

class BookManagementController extends GetxController {
  final AdminRepository _adminRepository = locator<AdminRepository>();
  final RxList<BookModel> books = <BookModel>[].obs;
  final Rx<BookFilterStatus> selectedFilter = BookFilterStatus.pending.obs;
  final RxBool isLoading = false.obs;
  final RxBool isInitialLoad = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBooks();
  }

  Future<void> loadBooks() async {
    if (isInitialLoad.value) {
    } else {
      isLoading.value = true;
    }
    
    errorMessage.value = '';

    try {
      final result = await _adminRepository.getAllBooks();
      
      result.fold(
        (error) {
          if (books.isEmpty) {
            errorMessage.value = error;
          }
          print('Error loading books: $error');
        },
        (loadedBooks) {
          books.value = loadedBooks;
          print('Loaded ${books.length} books from Firestore');
          print('Stats - Pending: $pendingCount, Approved: $approvedCount, Rejected: $rejectedCount');
          
          errorMessage.value = '';
        },
      );
    } catch (e) {
      if (books.isEmpty) {
        errorMessage.value = 'Terjadi kesalahan: ${e.toString()}';
      }
      print('Exception loading books: $e');
    } finally {
      isLoading.value = false;
      isInitialLoad.value = false;
    }
  }

  void setFilter(BookFilterStatus status) {
    selectedFilter.value = status;
  }

  void toggleSearchVisibility() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      searchQuery.value = '';
    }
  }

  void searchBooks(String query) {
    searchQuery.value = query;
  }

  List<BookModel> get filteredBooks {
    List<BookModel> filtered = books.toList();

    if (selectedFilter.value != BookFilterStatus.all) {
      filtered = filtered.where((book) {
        switch (selectedFilter.value) {
          case BookFilterStatus.pending:
            return book.approvalStatus.isPending;
          case BookFilterStatus.approved:
            return book.approvalStatus.isApproved;
          case BookFilterStatus.rejected:
            return book.approvalStatus.isRejected;
          case BookFilterStatus.all:
            return true;
        }
      }).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((book) {
        return book.title.toLowerCase().contains(query) ||
               book.author.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  int get pendingCount => books.where((b) => b.approvalStatus.isPending).length;
  int get approvedCount => books.where((b) => b.approvalStatus.isApproved).length;
  int get rejectedCount => books.where((b) => b.approvalStatus.isRejected).length;

  Future<void> refresh() async {
    await loadBooks();
  }

  Future<void> approveBook(String bookId, [String? notes]) async {
    try {
      final result = await _adminRepository.approveBook(bookId, 'admin_id');
      
      result.fold(
        (error) {
        },
        (_) {
          loadBooks();
        },
      );
    } catch (e) {
    }
  }

  Future<void> rejectBook(String bookId, String reason) async {
    try {
      final result = await _adminRepository.rejectBook(bookId, 'admin_id', reason);
      
      result.fold(
        (error) {
        },
        (_) {
          loadBooks();
        },
      );
    } catch (e) {
    }
  }

  Future<void> cancelApproval(String bookId) async {
    try {
      final result = await _adminRepository.cancelApproval(bookId, 'admin_id');
      
      result.fold(
        (error) {
        },
        (_) {
          loadBooks();
        },
      );
    } catch (e) {
    }
  }

  Future<void> cancelRejection(String bookId) async {
    try {
      final result = await _adminRepository.cancelRejection(bookId, 'admin_id');
      
      result.fold(
        (error) {
        },
        (_) {
          loadBooks();
        },
      );
    } catch (e) {
    }
  }
}


