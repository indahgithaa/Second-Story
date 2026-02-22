import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/report/model/report_model.dart';
import '../../services/report/report_repository.dart';
import '../../services/storage/supabase_storage_service.dart';
import '../../controllers/auth/auth_controller.dart';

class ReportController extends GetxController {
  final ReportRepository reportRepository = locator();
  final SupabaseStorageService storageService = SupabaseStorageService();

  // Form fields
  final description = ''.obs;
  final title = ''.obs;
  final selectedCategory = ''.obs;
  final selectedTopic = ''.obs;
  final attachments = <XFile>[].obs;
  final isSubmitting = false.obs;

  // My Reports
  final reports = <ReportModel>[].obs;
  final filteredReports = <ReportModel>[].obs;
  final selectedStatus = Rx<ReportStatus?>(null);
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Report Detail
  final currentReport = Rx<ReportModel?>(null);
  final isLoadingDetail = false.obs;
  final replyMessage = ''.obs;
  final replyAttachments = <XFile>[].obs;
  final isSendingReply = false.obs;

  // Book info for report
  ReportBookInfo? bookInfo;

  static const int maxAttachments = 5;

  final List<String> categories = ['Pembelian', 'Penjualan'];
  final List<String> topics = [
    'Pesanan',
    'Pembayaran',
    'Status Buku',
    'Pengiriman',
    'Pengembalian',
    'Lainnya',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ReportBookInfo) {
      bookInfo = args;
    }
  }

  // Image picking
  Future<void> pickImages() async {
    if (attachments.length >= maxAttachments) {
      Get.snackbar('Perhatian', 'Maksimal $maxAttachments gambar');
      return;
    }

    final picker = ImagePicker();
    final remaining = maxAttachments - attachments.length;
    final images = await picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (images.isNotEmpty) {
      final toAdd = images.take(remaining).toList();
      attachments.addAll(toAdd);
    }
  }

  void removeAttachment(int index) {
    if (index < attachments.length) {
      attachments.removeAt(index);
    }
  }

  // Reply image picking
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

  // Submit book report
  Future<void> submitBookReport() async {
    if (description.value.trim().isEmpty) {
      Get.snackbar('Perhatian', 'Jelaskan laporan Anda');
      return;
    }

    if (bookInfo == null) {
      Get.snackbar('Error', 'Informasi buku tidak ditemukan');
      return;
    }

    isSubmitting.value = true;
    try {
      List<String> uploadedUrls = [];
      if (attachments.isNotEmpty) {
        uploadedUrls = await _uploadImages(attachments);
      }

      final authController = Get.find<AuthController>();
      final reporterName = authController.currentUser.value?.username ?? 'User';

      final result = await reportRepository.createReport(
        type: ReportType.book,
        description: description.value.trim(),
        attachmentUrls: uploadedUrls,
        bookInfo: bookInfo,
        reporterName: reporterName,
      );

      result.fold(
        (error) {
          Get.snackbar('Error', error.message);
        },
        (report) {
          Get.offNamed(AppRoutes.reportSuccess);
        },
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Submit complaint
  Future<void> submitComplaint() async {
    if (selectedCategory.value.isEmpty) {
      Get.snackbar('Perhatian', 'Pilih kategori masalah');
      return;
    }
    if (selectedTopic.value.isEmpty) {
      Get.snackbar('Perhatian', 'Pilih topik masalah');
      return;
    }
    if (title.value.trim().isEmpty) {
      Get.snackbar('Perhatian', 'Masukkan judul laporan');
      return;
    }
    if (description.value.trim().isEmpty) {
      Get.snackbar('Perhatian', 'Jelaskan laporan Anda');
      return;
    }

    isSubmitting.value = true;
    try {
      List<String> uploadedUrls = [];
      if (attachments.isNotEmpty) {
        uploadedUrls = await _uploadImages(attachments);
      }

      final authController = Get.find<AuthController>();
      final reporterName = authController.currentUser.value?.username ?? 'User';

      final result = await reportRepository.createReport(
        type: ReportType.complaint,
        description: description.value.trim(),
        attachmentUrls: uploadedUrls,
        category: selectedCategory.value,
        topic: selectedTopic.value,
        title: title.value.trim(),
        reporterName: reporterName,
      );

      result.fold(
        (error) {
          Get.snackbar('Error', error.message);
        },
        (report) {
          Get.offNamed(AppRoutes.reportSuccess);
        },
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Load my reports
  Future<void> loadMyReports() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await reportRepository.getMyReports(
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

  // Load report detail
  Future<void> loadReportDetail(String reportId) async {
    isLoadingDetail.value = true;

    final result = await reportRepository.getReportById(reportId);
    result.fold(
      (error) {
        Get.snackbar('Error', error.message);
      },
      (report) {
        currentReport.value = report;
        // Mark as read if needed
        if (report.hasUnreadReply && report.lastReplyBy == 'admin') {
          reportRepository.markAsRead(reportId);
        }
      },
    );

    isLoadingDetail.value = false;
  }

  // Send reply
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
      final senderName = authController.currentUser.value?.username ?? 'User';

      final result = await reportRepository.addReply(
        reportId: reportId,
        message: replyMessage.value.trim(),
        senderName: senderName,
        senderRole: 'buyer',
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

  // Cancel report
  Future<void> cancelReport(String reportId) async {
    final result = await reportRepository.deleteReport(reportId);
    result.fold(
      (error) {
        Get.snackbar('Error', error.message);
      },
      (success) {
        Get.back();
        loadMyReports();
        Get.snackbar('Berhasil', 'Laporan berhasil dibatalkan');
      },
    );
  }

  void navigateToDetail(ReportModel report) {
    Get.toNamed(AppRoutes.reportDetail, arguments: report.id);
  }

  void navigateToMyReports() {
    Get.toNamed(AppRoutes.myReports);
  }
}
