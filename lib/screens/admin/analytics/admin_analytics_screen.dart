import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/dashboard/admin_dashboard_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/screens/admin/dashboard/widgets/admin_analytics_row.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminDashboardController>();

    return Scaffold(
      backgroundColor: AppColors.colorBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.loadDashboardStats(),
          color: AppColors.colorPrimary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: AppSpacing.m),
                _buildSalesAnalytics(controller),
                const SizedBox(height: AppSpacing.m),
                _buildUserAnalytics(controller),
                const SizedBox(height: AppSpacing.m),
                _buildBookAnalytics(controller),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Analytics',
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

  Widget _buildSalesAnalytics(AdminDashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Penjualan',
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
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const AdminAnalyticsRow(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Total Transaksi',
                  value: '1,234',
                  percentage: 12.5,
                  color: AppColors.colorGreen,
                ),
                const Divider(height: 24),
                const AdminAnalyticsRow(
                  icon: Icons.attach_money,
                  title: 'Total Revenue',
                  value: 'Rp 45.6M',
                  percentage: 8.3,
                  color: AppColors.colorBlue,
                ),
                const Divider(height: 24),
                const AdminAnalyticsRow(
                  icon: Icons.trending_up,
                  title: 'Rata-rata Transaksi',
                  value: 'Rp 36.9K',
                  percentage: -2.4,
                  color: AppColors.colorOrange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserAnalytics(AdminDashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengguna',
            style: TextStyles.dark18Bold,
          ),
          const SizedBox(height: AppSpacing.s),
          Obx(() => Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorWhite,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.colorBlack.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    AdminAnalyticsRow(
                      icon: Icons.people_outline,
                      title: 'Total Pengguna',
                      value: controller.totalUsers.toString(),
                      percentage: 15.2,
                      color: AppColors.colorPrimary,
                    ),
                    const Divider(height: 24),
                    AdminAnalyticsRow(
                      icon: Icons.store_outlined,
                      title: 'Total Seller',
                      value: '${controller.pendingVerifications + 120}',
                      percentage: 5.8,
                      color: AppColors.colorGreen,
                    ),
                    const Divider(height: 24),
                    const AdminAnalyticsRow(
                      icon: Icons.verified_outlined,
                      title: 'Total Trusted Seller',
                      value: '85',
                      percentage: 3.2,
                      color: AppColors.colorBlue,
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBookAnalytics(AdminDashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buku',
            style: TextStyles.dark18Bold,
          ),
          const SizedBox(height: AppSpacing.s),
          Obx(() => Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorWhite,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.colorBlack.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    AdminAnalyticsRow(
                      icon: Icons.book_outlined,
                      title: 'Total Buku',
                      value: '${controller.pendingBooks + 450}',
                      percentage: 18.7,
                      color: AppColors.colorBlue,
                    ),
                    const Divider(height: 24),
                    AdminAnalyticsRow(
                      icon: Icons.pending_outlined,
                      title: 'Pending Approval',
                      value: controller.pendingBooks.toString(),
                      percentage: -5.3,
                      color: AppColors.colorOrange,
                    ),
                    const Divider(height: 24),
                    const AdminAnalyticsRow(
                      icon: Icons.verified_outlined,
                      title: 'Buku Disetujui',
                      value: '450',
                      percentage: 12.1,
                      color: AppColors.colorGreen,
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
