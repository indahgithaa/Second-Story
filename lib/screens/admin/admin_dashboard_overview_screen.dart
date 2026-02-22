import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/admin/admin_dashboard_controller.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import 'admin_books_screen.dart';
import 'seller_verification_screen.dart';
import 'admin_reports_screen.dart';
import 'user_management_screen.dart';

class AdminDashboardOverviewScreen extends StatelessWidget {
  const AdminDashboardOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminDashboardController());
    final authController = Get.find<AuthController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(authController),
                  const SizedBox(height: AppSpacing.m),
                  _buildStatsCards(controller),
                  const SizedBox(height: AppSpacing.m),
                  _buildQuickActions(controller),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthController authController) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Dashboard',
            style: TextStyles.dark24Bold,
          ),
          IconButton(
            onPressed: () {

            },
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.colorBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(AdminDashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Obx(() {
        if (controller.isLoadingStats.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.l),
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Buku Pending',
                    count: controller.pendingBooks,
                    icon: Icons.book_outlined,
                    color: AppColors.colorOrange,
                    onTap: () => Get.to(() => const AdminBooksScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: _StatCard(
                    title: 'Seller Terverifikasi',
                    count: controller.pendingVerifications,
                    icon: Icons.verified_user_outlined,
                    color: AppColors.colorBlue,
                    onTap: () => Get.to(() => const SellerVerificationScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Komplain Aktif',
                    count: controller.openComplaints,
                    icon: Icons.report_problem_outlined,
                    color: AppColors.colorRed,
                    onTap: () => Get.to(() => const AdminReportsScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: _StatCard(
                    title: 'Total Pengguna',
                    count: controller.totalUsers,
                    icon: Icons.people_outlined,
                    color: AppColors.colorGreen,
                    onTap: () => Get.to(() => const UserManagementScreen()),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildQuickActions(AdminDashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aksi Cepat',
            style: TextStyles.dark18Bold,
          ),
          const SizedBox(height: AppSpacing.s),
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColors.colorWhite,
              borderRadius: BorderRadius.circular(AppRadius.large),
              boxShadow: [
                BoxShadow(
                  color: AppColors.colorBlack.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _QuickActionItem(
                  icon: Icons.library_books_outlined,
                  title: 'Kelola Buku',
                  subtitle: 'Review dan approval buku',
                  onTap: () => Get.to(() => const AdminBooksScreen()),
                ),
                const Divider(height: 24),
                _QuickActionItem(
                  icon: Icons.store_outlined,
                  title: 'Kelola Seller',
                  subtitle: 'Verifikasi seller baru',
                  onTap: () => Get.to(() => const SellerVerificationScreen()),
                ),
                const Divider(height: 24),
                _QuickActionItem(
                  icon: Icons.people_alt_outlined,
                  title: 'Kelola Laporan dan Komplain',
                  subtitle: 'Manajemen komplain pengguna',
                  onTap: () => Get.to(() => const AdminReportsScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeString = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              count.toString(),
              style: TextStyles.dark24Bold.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyles.dark14Semibold.copyWith(fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              'Terakhir update $timeString',
              style: TextStyles.grey12Regular.copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.colorPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                icon,
                color: AppColors.colorPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyles.dark14Semibold,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyles.grey12Regular,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.colorGrey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

