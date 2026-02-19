import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:second_story/services/admin/admin_service.dart';
import 'package:second_story/models/complaint_model.dart';
import 'package:second_story/controllers/admin/admin_dashboard_controller.dart';

class ComplaintManagementController extends GetxController {
  final AdminService _adminService = Get.find<AdminService>();

  final RxString statusFilter = 'open'.obs;
  final RxBool isLoading = false.obs;

  Stream<List<ComplaintModel>> get complaints {
    return _adminService.getComplaints(statusFilter: statusFilter.value);
  }

  void setStatusFilter(String status) {
    statusFilter.value = status;
  }

  void showResolveDialog(BuildContext context, ComplaintModel complaint) {
    final resolutionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Complaint'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Subject: ${complaint.subject}'),
            const SizedBox(height: 8),
            Text('From: User ${complaint.userId.substring(0, 8)}...'),
            const SizedBox(height: 16),
            TextField(
              controller: resolutionController,
              decoration: const InputDecoration(
                labelText: 'Resolution Notes *',
                border: OutlineInputBorder(),
                hintText: 'Describe how this was resolved',
              ),
              maxLines: 4,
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
              if (resolutionController.text.trim().isEmpty) {
                Get.snackbar('Error', 'Please provide resolution notes');
                return;
              }
              Navigator.pop(context);
              await resolveComplaint(complaint.id, resolutionController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
  }

  Future<void> resolveComplaint(String complaintId, String resolution) async {
    isLoading.value = true;
    try {
      await _adminService.resolveComplaint(complaintId, resolution);
      Get.find<AdminDashboardController>().refresh();
    } catch (e) {
      Get.snackbar('Error', 'Failed to resolve: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
