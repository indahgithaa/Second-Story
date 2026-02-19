import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin/admin_controller.dart';
import '../../services/admin/models/complaint_model.dart';
import '../../styles/app_colors.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final controller = Get.find<AdminController>();

  @override
  void initState() {
    super.initState();
    controller.loadComplaints();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Complaints'),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<ComplaintStatus?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) => controller.loadComplaints(status: status),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All'),
              ),
              ...ComplaintStatus.values.map((status) => PopupMenuItem(
                value: status,
                child: Text(status.displayName),
              )),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingComplaints.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.complaints.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No complaints',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadComplaints(
            status: controller.complaintFilter.value,
          ),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.complaints.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final complaint = controller.complaints[index];
              return _ComplaintCard(
                complaint: complaint,
                controller: controller,
              );
            },
          ),
        );
      }),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final AdminController controller;

  const _ComplaintCard({
    required this.complaint,
    required this.controller,
  });

  Color _getStatusColor() {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return Colors.red;
      case ComplaintStatus.investigating:
        return Colors.orange;
      case ComplaintStatus.resolved:
        return Colors.green;
      case ComplaintStatus.closed:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(
          Icons.report_problem,
          color: _getStatusColor(),
        ),
        title: Text(
          complaint.subject,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('From: ${complaint.userName}'),
            const SizedBox(height: 4),
            Chip(
              label: Text(complaint.status.displayName),
              backgroundColor: _getStatusColor().withOpacity(0.1),
              labelStyle: TextStyle(color: _getStatusColor()),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Description:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(complaint.description),
                const SizedBox(height: 16),
                Text(
                  'Email: ${complaint.userEmail}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Date: ${complaint.createdAt.toString().split('.')[0]}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                if (complaint.adminResponse != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Admin Response:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(complaint.adminResponse!),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!complaint.status.isResolved) ...[
                      OutlinedButton(
                        onPressed: () => controller.updateComplaintStatus(
                          complaint.id,
                          ComplaintStatus.investigating,
                        ),
                        child: const Text('Mark as Investigating'),
                      ),
                      ElevatedButton(
                        onPressed: () => _showResponseDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Resolve'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showResponseDialog(BuildContext context) {
    final responseController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Complaint'),
        content: TextField(
          controller: responseController,
          decoration: const InputDecoration(
            labelText: 'Response to user',
            hintText: 'Explain how the issue was resolved...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (responseController.text.trim().isNotEmpty) {
                controller.updateComplaintStatus(
                  complaint.id,
                  ComplaintStatus.resolved,
                  response: responseController.text.trim(),
                );
                Get.back();
              } else {
                Get.snackbar('Error', 'Please provide a response');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
  }
}
