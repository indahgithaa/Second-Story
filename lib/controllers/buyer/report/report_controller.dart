import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/services/buyer/report/report_repository.dart';
import 'package:second_story/services/shared/storage/supabase_storage_service.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class ReportController extends GetxController {
  final ReportRepository reportRepository = locator();
  final SupabaseStorageService storageService = SupabaseStorageService();

  final description = ''.obs;
  final title = ''.obs;
  final selectedCategory = ''.obs;
  final selectedTopic = ''.obs;
  final attachments = <XFile>[].obs;
  final isSubmitting = false.obs;

  final reports = <ReportModel>[].obs;
  final filteredReports = <ReportModel>[].obs;
  final selectedStatus = Rx<ReportStatus?>(null);
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final currentReport = Rx<ReportModel?>(null);
  final isLoadingDetail = false.obs;
  final replyMessage = ''.obs;
  final replyAttachments = <XFile>[].obs;
  final isSendingReply = false.obs;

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

  Future<void> pickImages() async {
    if (attachments.length >= maxAttachments) {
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

  Future<void> pickReplyImages() async {
    if (replyAttachments.length >= maxAttachments) {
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

  Future<void> submitBookReport() async {
    if (description.value.trim().isEmpty) {
      return;
    }

    if (bookInfo == null) {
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
        },
        (report) {
          Get.offNamed(AppRoutes.reportSuccess);
        },
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> submitComplaint() async {
    if (selectedCategory.value.isEmpty) {
      return;
    }
    if (selectedTopic.value.isEmpty) {
      return;
    }
    if (title.value.trim().isEmpty) {
      return;
    }
    if (description.value.trim().isEmpty) {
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
        },
        (report) {
          Get.offNamed(AppRoutes.reportSuccess);
        },
      );
    } finally {
      isSubmitting.value = false;
    }
  }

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

  Future<void> loadReportDetail(String reportId) async {
    isLoadingDetail.value = true;

    final result = await reportRepository.getReportById(reportId);
    result.fold(
      (error) {
      },
      (report) {
        currentReport.value = report;
        if (report.hasUnreadReply && report.lastReplyBy == 'admin') {
          reportRepository.markAsRead(reportId);
        }
      },
    );

    isLoadingDetail.value = false;
  }

  Future<void> sendReply(String reportId) async {
    if (replyMessage.value.trim().isEmpty && replyAttachments.isEmpty) {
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

  Future<void> cancelReport(String reportId) async {
    final result = await reportRepository.deleteReport(reportId);
    result.fold(
      (error) {
      },
      (success) {
        Get.back();
        loadMyReports();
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
