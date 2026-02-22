import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/report/model/report_model.dart';
import '../../services/report/report_repository.dart';
import '../../services/storage/supabase_storage_service.dart';
import '../../controllers/auth/auth_controller.dart';

class AdminReportController extends GetxController {
  final ReportRepository reportRepository = locator();
  final SupabaseStorageService storageService = SupabaseStorageService();

  final reports = <ReportModel>[].obs;
  final filteredReports = <ReportModel>[].obs;
  final selectedStatus = Rx<ReportStatus?>(null);
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Detail
  final currentReport = Rx<ReportModel?>(null);
  final isLoadingDetail = false.obs;
  final replyMessage = ''.obs;
  final replyAttachments = <XFile>[].obs;
  final isSendingReply = false.obs;

  static const int maxAttachments = 5;

  @override
  void onInit() {
    super.onInit();
    loadAllReports();
  }

  Future<void> loadAllReports() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await reportRepository.getAllReports(
      status: selectedStatus.value,
    );

    result.fold(
      (error) {
        errorMessage.value = error.message;
      },
      (data) {
        reports.value = data;
        _applyFilter();
      },
    );

    isLoading.value = false;
  }

  void filterByStatus(ReportStatus? status) {
    selectedStatus.value = status;
    _applyFilter();
  }

  void _applyFilter() {
    if (selectedStatus.value == null) {
      filteredReports.value = reports;
    } else {
      filteredReports.value = reports
          .where((r) => r.status == selectedStatus.value)
          .toList();
    }
  }

  Future<void> loadReportDetail(String reportId) async {
    isLoadingDetail.value = true;

    final result = await reportRepository.getReportById(reportId);
    result.fold(
      (error) {
        Get.snackbar('Error', error.message);
      },
      (report) {
        currentReport.value = report;
        // Mark as read if there's an unread reply from buyer
        if (report.hasUnreadReply && report.lastReplyBy == 'buyer') {
          reportRepository.markAsRead(reportId);
        }
      },
    );

    isLoadingDetail.value = false;
  }

  // Image picking for reply
  Future<void> pickReplyImages() async {
    if (replyAttachments.length >= maxAttachments) {
      Get.snackbar('Perhatian', 'Maksimal $maxAttachments gambar');
      return;
    }

    final picker = ImagePicker();
    final remaining = maxAttachments - replyAttachments.length;
    final images = await picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (images.isNotEmpty) {
      final toAdd = images.take(remaining).toList();
      replyAttachments.addAll(toAdd);
    }
  }

  void removeReplyAttachment(int index) {
    if (index < replyAttachments.length) {
      replyAttachments.removeAt(index);
    }
  }

  Future<List<String>> _uploadImages(List<XFile> images) async {
    final urls = <String>[];
    for (final image in images) {
      final result = await storageService.uploadProductImage(image);
      result.fold(
        (error) => print('Upload error: ${error.message}'),
        (url) => urls.add(url),
      );
    }
    return urls;
  }

  // Send admin reply
  Future<void> sendReply(String reportId) async {
    if (replyMessage.value.trim().isEmpty && replyAttachments.isEmpty) {
      Get.snackbar('Perhatian', 'Tulis balasan Anda');
      return;
    }

    isSendingReply.value = true;
    try {
      List<String> uploadedUrls = [];
      if (replyAttachments.isNotEmpty) {
        uploadedUrls = await _uploadImages(replyAttachments);
      }

      final authController = Get.find<AuthController>();
      final senderName = authController.currentUser.value?.username ?? 'Admin';

      final result = await reportRepository.addReply(
        reportId: reportId,
        message: replyMessage.value.trim(),
        senderName: senderName,
        senderRole: 'admin',
        attachmentUrls: uploadedUrls,
      );

      result.fold(
        (error) {
          Get.snackbar('Error', error.message);
        },
        (reply) {
          replyMessage.value = '';
          replyAttachments.clear();
          loadReportDetail(reportId);
        },
      );
    } finally {
      isSendingReply.value = false;
    }
  }

  // Close report
  Future<void> closeReport(String reportId) async {
    final result = await reportRepository.updateReportStatus(
      reportId: reportId,
      newStatus: ReportStatus.closed,
    );

    result.fold(
      (error) {
        Get.snackbar('Error', error.message);
      },
      (success) {
        loadReportDetail(reportId);
        loadAllReports();
        Get.snackbar('Berhasil', 'Laporan berhasil ditutup');
      },
    );
  }

  void navigateToDetail(ReportModel report) {
    Get.toNamed(AppRoutes.adminReportDetail, arguments: report.id);
  }
}
