import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/dashboard/admin_dashboard_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/screens/admin/books/admin_books_screen.dart';
import 'package:second_story/screens/admin/sellers/seller_verification_screen.dart';
import 'package:second_story/screens/admin/reports/admin_reports_screen.dart';
import 'package:second_story/screens/admin/user_management/user_management_screen.dart';
import 'widgets/admin_dashboard_quick_action_item.dart';
import 'widgets/admin_dashboard_stat_card.dart';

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
                  child: AdminDashboardStatCard(
                    title: 'Buku Pending',
                    count: controller.pendingBooks,
                    icon: Icons.book_outlined,
                    color: AppColors.colorOrange,
                    onTap: () => Get.to(() => const AdminBooksScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: AdminDashboardStatCard(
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
                  child: AdminDashboardStatCard(
                    title: 'Komplain Aktif',
                    count: controller.openComplaints,
                    icon: Icons.report_problem_outlined,
                    color: AppColors.colorRed,
                    onTap: () => Get.to(() => const AdminReportsScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: AdminDashboardStatCard(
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
                AdminDashboardQuickActionItem(
                  icon: Icons.library_books_outlined,
                  title: 'Kelola Buku',
                  subtitle: 'Review dan approval buku',
                  onTap: () => Get.to(() => const AdminBooksScreen()),
                ),
                const Divider(height: 24),
                AdminDashboardQuickActionItem(
                  icon: Icons.store_outlined,
                  title: 'Kelola Seller',
                  subtitle: 'Verifikasi seller baru',
                  onTap: () => Get.to(() => const SellerVerificationScreen()),
                ),
                const Divider(height: 24),
                AdminDashboardQuickActionItem(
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

