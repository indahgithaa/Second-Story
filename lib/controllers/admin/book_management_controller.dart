import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:second_story/services/admin/supabase_admin_service.dart';
import 'package:second_story/services/book/model/book_model.dart';
import '../../screens/admin/admin_books_screen.dart';

class BookManagementController extends GetxController {
  final SupabaseAdminService _adminService = SupabaseAdminService();

  final RxList<BookModel> books = <BookModel>[].obs;
  final Rx<BookFilterStatus> selectedFilter = BookFilterStatus.all.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBooks();
  }

  Future<void> loadBooks() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminService.getAllBooks(
      statusFilter: _getStatusString(),
    );

    result.fold(
      (error) => errorMessage.value = error,
      (bookList) {
        books.value = bookList.map((map) => _mapToBookModel(map)).toList();
      },
    );

    isLoading.value = false;
  }

  String _getStatusString() {
    switch (selectedFilter.value) {
      case BookFilterStatus.pending:
        return 'pending';
      case BookFilterStatus.approved:
        return 'approved';
      case BookFilterStatus.rejected:
        return 'rejected';
      case BookFilterStatus.all:
        return '';
    }
  }

  BookModel _mapToBookModel(Map<String, dynamic> map) {
    return BookModel.fromJson(map);
  }

  void setFilter(BookFilterStatus status) {
    selectedFilter.value = status;
    loadBooks();
  }

  List<BookModel> get filteredBooks {
    if (selectedFilter.value == BookFilterStatus.all) {
      return books;
    }
    return books.where((book) {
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

  int get pendingCount => books.where((b) => b.approvalStatus.isPending).length;
  int get approvedCount => books.where((b) => b.approvalStatus.isApproved).length;
  int get rejectedCount => books.where((b) => b.approvalStatus.isRejected).length;

  Future<void> refresh() async {
    await loadBooks();
  }

  Future<void> approveBook(String bookId, [String? notes]) async {
    isLoading.value = true;
    final result = await _adminService.approveBook(
      bookId: bookId,
      notes: notes,
    );

    result.fold(
      (error) {
        Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
      },
      (response) {
        Get.snackbar(
          'Success',
          'Buku berhasil disetujui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        loadBooks();
      },
    );
    isLoading.value = false;
  }

  Future<void> rejectBook(String bookId, String reason) async {
    isLoading.value = true;
    final result = await _adminService.rejectBook(
      bookId: bookId,
      rejectionReason: reason,
    );

    result.fold(
      (error) {
        Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
      },
      (response) {
        Get.snackbar(
          'Success',
          'Buku ditolak',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        loadBooks();
      },
    );
    isLoading.value = false;
  }
}


