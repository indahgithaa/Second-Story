import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:second_story/services/admin/dashboard/admin_service.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/controllers/admin/dashboard/admin_dashboard_controller.dart';

class BookApprovalController extends GetxController {
  final AdminService _adminService = Get.find<AdminService>();

  final RxString statusFilter = 'pending'.obs;
  final RxBool isLoading = false.obs;

  Stream<List<BookModel>> get books {
    return _adminService.getBooks(statusFilter: statusFilter.value);
  }

  void setStatusFilter(String status) {
    statusFilter.value = status;
  }

  void showApproveDialog(BuildContext context, BookModel book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Book'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${book.title}'),
            Text('Author: ${book.author}'),
            Text('Condition: ${book.conditionLabel}'),
            Text('Price: Rp ${book.price.toStringAsFixed(0)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await approveBook(book.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void showRejectDialog(BuildContext context, BookModel book) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Book'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${book.title}'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason *',
                border: OutlineInputBorder(),
                hintText: 'e.g., Images not clear, wrong condition',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(context);
              await rejectBook(book.id, reasonController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Future<void> approveBook(String bookId) async {
    isLoading.value = true;
    try {
      await _adminService.approveBook(bookId);
      Get.find<AdminDashboardController>().refresh();
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rejectBook(String bookId, String reason) async {
    isLoading.value = true;
    try {
      await _adminService.rejectBook(bookId, reason);
      Get.find<AdminDashboardController>().refresh();
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }
}
