import 'package:get/get.dart';
import 'package:second_story/services/admin/supabase_admin_service.dart';
import 'package:second_story/models/profile_model.dart';
import 'package:second_story/models/admin_log_model.dart';
import 'package:second_story/models/admin_statistics_model.dart';

class SuperAdminDashboardController extends GetxController {
  final SupabaseAdminService _adminService = SupabaseAdminService();

  final Rx<ProfileModel?> currentUserProfile = Rx<ProfileModel?>(null);
  final Rx<AdminStatisticsModel?> statistics = Rx<AdminStatisticsModel?>(null);
  final RxList<ProfileModel> allUsers = <ProfileModel>[].obs;
  final RxList<AdminLogModel> recentLogs = <AdminLogModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt currentPage = 0.obs;
  final RxInt itemsPerPage = 20.obs;

  @override
  void onInit() {
    super.onInit();
    initializeDashboard();
  }

  Future<void> initializeDashboard() async {
    await loadCurrentUserProfile();
    if (currentUserProfile.value?.role.isSuperAdmin ?? false) {
      await Future.wait([
        loadStatistics(),
        loadAllUsers(),
        loadRecentLogs(),
      ]);
    } else {
      errorMessage.value = 'Unauthorized: Super Admin access required';
    }
  }

  Future<void> loadCurrentUserProfile() async {
    isLoading.value = true;
    final result = await _adminService.getCurrentUserProfile();
    result.fold(
      (error) => errorMessage.value = error,
      (profile) => currentUserProfile.value = profile,
    );
    isLoading.value = false;
  }

  Future<void> loadAllUsers({
    UserRole? roleFilter,
    bool? activeFilter,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminService.getAllUsers(
      filterByRole: roleFilter,
      filterByActive: activeFilter,
      limit: itemsPerPage.value,
      offset: currentPage.value * itemsPerPage.value,
    );

    result.fold(
      (error) => errorMessage.value = error,
      (users) => allUsers.value = users,
    );

    isLoading.value = false;
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      await loadAllUsers();
      return;
    }

    isLoading.value = true;
    final result = await _adminService.searchUsers(query);
    result.fold(
      (error) => errorMessage.value = error,
      (users) => allUsers.value = users,
    );
    isLoading.value = false;
  }

  Future<bool> promoteUserToAdmin({
    required String userId,
    String? reason,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminService.promoteUserToAdmin(
      userId: userId,
      reason: reason,
    );

    bool success = false;
    result.fold(
      (error) {
        errorMessage.value = error;
        Get.snackbar(
          'Error',
          error,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (response) {
        success = true;
        Get.snackbar(
          'Success',
          'User promoted to admin successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadAllUsers();
        loadStatistics();
        loadRecentLogs();
      },
    );

    isLoading.value = false;
    return success;
  }

  Future<bool> demoteAdminToUser({
    required String userId,
    required UserRole newRole,
    String? reason,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminService.demoteAdminToUser(
      userId: userId,
      newRole: newRole,
      reason: reason,
    );

    bool success = false;
    result.fold(
      (error) {
        errorMessage.value = error;
        Get.snackbar(
          'Error',
          error,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (response) {
        success = true;
        Get.snackbar(
          'Success',
          'Admin demoted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadAllUsers();
        loadStatistics();
        loadRecentLogs();
      },
    );

    isLoading.value = false;
    return success;
  }

  Future<void> loadStatistics() async {
    final result = await _adminService.getAdminStatistics();
    result.fold(
      (error) => errorMessage.value = error,
      (stats) => statistics.value = stats,
    );
  }

  Future<void> loadRecentLogs({String? actionFilter}) async {
    final result = await _adminService.getAdminLogs(
      actionFilter: actionFilter,
      limit: 50,
    );
    result.fold(
      (error) => errorMessage.value = error,
      (logs) => recentLogs.value = logs,
    );
  }

  void nextPage() {
    currentPage.value++;
    loadAllUsers();
  }

  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
      loadAllUsers();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadStatistics(),
      loadAllUsers(),
      loadRecentLogs(),
    ]);
  }

  bool get isSuperAdmin => currentUserProfile.value?.role.isSuperAdmin ?? false;

  String getRoleBadgeText(UserRole role) {
    switch (role) {
      case UserRole.buyer:
        return 'Buyer';
      case UserRole.seller:
        return 'Seller';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }

  String getActionText(String action) {
    switch (action) {
      case 'promote_to_admin':
        return 'Promoted to Admin';
      case 'demote_admin':
        return 'Demoted Admin';
      case 'approve_book':
        return 'Approved Book';
      case 'reject_book':
        return 'Rejected Book';
      case 'approve_seller_verification':
        return 'Approved Seller';
      case 'reject_seller_verification':
        return 'Rejected Seller';
      default:
        return action;
    }
  }
}
