import 'package:get/get.dart';
import 'package:second_story/services/admin/admin_service.dart';

class AdminDashboardController extends GetxController {
  final AdminService _adminService = Get.find<AdminService>();

  final RxMap<String, int> stats = <String, int>{}.obs;
  final RxBool isLoadingStats = false.obs;

  final RxInt currentTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardStats();
  }

  Future<void> loadDashboardStats() async {
    isLoadingStats.value = true;
    try {
      final dashboardStats = await _adminService.getDashboardStats();
      stats.value = dashboardStats;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load stats: $e');
    } finally {
      isLoadingStats.value = false;
    }
  }

  int get pendingVerifications => stats['pendingVerifications'] ?? 0;
  int get pendingBooks => stats['pendingBooks'] ?? 0;
  int get openComplaints => stats['openComplaints'] ?? 0;
  int get totalUsers => stats['totalUsers'] ?? 0;

  void changeTab(int index) {
    currentTab.value = index;
  }

  Future<void> refresh() async {
    await loadDashboardStats();
  }
}
