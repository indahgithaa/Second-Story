import 'package:get/get.dart';
import '../../services/admin/admin_repository.dart';
import '../../services/admin/admin_auth_service.dart';
import '../../services/book/model/book_model.dart';
import '../../services/admin/models/complaint_model.dart';
import '../../services/admin/models/seller_verification_model.dart';
import '../../services/auth/models/user_role.dart';
import '../../di/application_module.dart';
import '../auth/auth_controller.dart';

class AdminController extends GetxController {
  final AdminRepository _adminRepository = locator<AdminRepository>();
  final AdminAuthService _adminAuthService = locator<AdminAuthService>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxMap<String, int> dashboardStats = <String, int>{}.obs;

  final RxList<BookModel> pendingBooks = <BookModel>[].obs;
  final RxBool isLoadingBooks = false.obs;

  final RxList<ComplaintModel> complaints = <ComplaintModel>[].obs;
  final RxBool isLoadingComplaints = false.obs;
  final Rx<ComplaintStatus?> complaintFilter = Rx<ComplaintStatus?>(null);

  final RxList<SellerVerificationRequest> pendingVerifications = <SellerVerificationRequest>[].obs;
  final RxBool isLoadingVerifications = false.obs;

  final RxList<Map<String, dynamic>> users = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingUsers = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardStats();
  }

  Future<void> loadDashboardStats() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminRepository.getDashboardStats();
    result.fold(
      (error) => errorMessage.value = error,
      (stats) => dashboardStats.value = Map<String, int>.from(stats),
    );

    isLoading.value = false;
  }

  Future<void> loadPendingBooks() async {
    isLoadingBooks.value = true;
    errorMessage.value = '';

    final result = await _adminRepository.getPendingBooks();
    result.fold(
      (error) => errorMessage.value = error,
      (books) => pendingBooks.value = books,
    );

    isLoadingBooks.value = false;
  }

  Future<void> approveBook(String bookId) async {
    final authController = Get.find<AuthController>();
    final adminId = authController.currentUser.value?.uid;

    if (adminId == null) {
      Get.snackbar('Error', 'Admin ID not found');
      return;
    }

    isLoading.value = true;

    final result = await _adminRepository.approveBook(bookId, adminId);
    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'Book approved successfully');
        pendingBooks.removeWhere((book) => book.id == bookId);
        loadDashboardStats();
      },
    );

    isLoading.value = false;
  }

  Future<void> rejectBook(String bookId, String reason) async {
    final authController = Get.find<AuthController>();
    final adminId = authController.currentUser.value?.uid;

    if (adminId == null) {
      Get.snackbar('Error', 'Admin ID not found');
      return;
    }

    isLoading.value = true;

    final result = await _adminRepository.rejectBook(bookId, adminId, reason);
    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'Book rejected');
        pendingBooks.removeWhere((book) => book.id == bookId);
        loadDashboardStats();
      },
    );

    isLoading.value = false;
  }

  Future<void> loadComplaints({ComplaintStatus? status}) async {
    isLoadingComplaints.value = true;
    errorMessage.value = '';
    complaintFilter.value = status;

    final result = await _adminRepository.getComplaints(status: status);
    result.fold(
      (error) => errorMessage.value = error,
      (loadedComplaints) => complaints.value = loadedComplaints,
    );

    isLoadingComplaints.value = false;
  }

  Future<void> updateComplaintStatus(
    String complaintId,
    ComplaintStatus status, {
    String? response,
  }) async {
    final authController = Get.find<AuthController>();
    final adminId = authController.currentUser.value?.uid;

    if (adminId == null) {
      Get.snackbar('Error', 'Admin ID not found');
      return;
    }

    isLoading.value = true;

    final result = await _adminRepository.updateComplaintStatus(
      complaintId,
      status,
      adminId,
      response: response,
    );

    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'Complaint updated');
        loadComplaints(status: complaintFilter.value);
        loadDashboardStats();
      },
    );

    isLoading.value = false;
  }

  Future<void> loadPendingVerifications() async {
    isLoadingVerifications.value = true;
    errorMessage.value = '';

    final result = await _adminRepository.getPendingVerifications();
    result.fold(
      (error) => errorMessage.value = error,
      (verifications) => pendingVerifications.value = verifications,
    );

    isLoadingVerifications.value = false;
  }

  Future<void> approveSellerVerification(String verificationId, String userId) async {
    final authController = Get.find<AuthController>();
    final adminId = authController.currentUser.value?.uid;

    if (adminId == null) {
      Get.snackbar('Error', 'Admin ID not found');
      return;
    }

    isLoading.value = true;

    final result = await _adminRepository.approveSellerVerification(
      verificationId,
      userId,
      adminId,
    );

    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'Seller verified as trusted');
        pendingVerifications.removeWhere((v) => v.id == verificationId);
        loadDashboardStats();
      },
    );

    isLoading.value = false;
  }

  Future<void> rejectSellerVerification(String verificationId, String reason) async {
    final authController = Get.find<AuthController>();
    final adminId = authController.currentUser.value?.uid;

    if (adminId == null) {
      Get.snackbar('Error', 'Admin ID not found');
      return;
    }

    isLoading.value = true;

    final result = await _adminRepository.rejectSellerVerification(
      verificationId,
      adminId,
      reason,
    );

    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'Seller verification rejected');
        pendingVerifications.removeWhere((v) => v.id == verificationId);
        loadDashboardStats();
      },
    );

    isLoading.value = false;
  }

  Future<void> loadUsers({String? role}) async {
    isLoadingUsers.value = true;
    errorMessage.value = '';

    final result = await _adminRepository.getUsers(role: role);
    result.fold(
      (error) => errorMessage.value = error,
      (loadedUsers) => users.value = loadedUsers,
    );

    isLoadingUsers.value = false;
  }

  Future<void> promoteUser(String userId, UserRole newRole) async {
    isLoading.value = true;

    final result = await _adminAuthService.promoteUser(userId, newRole);
    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'User promoted to ${newRole.displayName}');
        loadUsers();
      },
    );

    isLoading.value = false;
  }

  Future<void> demoteUser(String userId) async {
    isLoading.value = true;

    final result = await _adminAuthService.demoteUser(userId);
    result.fold(
      (error) => Get.snackbar('Error', error),
      (_) {
        Get.snackbar('Success', 'User demoted to buyer');
        loadUsers();
      },
    );

    isLoading.value = false;
  }
}
