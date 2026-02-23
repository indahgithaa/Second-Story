import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/dashboard/admin_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/screens/admin/books/admin_books_screen.dart';
import 'package:second_story/screens/admin/reports/admin_reports_screen.dart';
import 'package:second_story/screens/admin/sellers/seller_verification_screen.dart';
import 'package:second_story/screens/admin/user_management/user_management_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.loadDashboardStats(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final stats = controller.dashboardStats;
                
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Pending Books',
                            count: stats['pending_books'] ?? 0,
                            icon: Icons.book_outlined,
                            color: Colors.orange,
                            onTap: () => Get.to(() => const AdminBooksScreen()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Active Complaints',
                            count: stats['active_complaints'] ?? 0,
                            icon: Icons.report_problem_outlined,
                            color: Colors.red,
                            onTap: () => Get.to(() => const AdminReportsScreen()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Pending Verifications',
                            count: stats['pending_verifications'] ?? 0,
                            icon: Icons.verified_user_outlined,
                            color: Colors.blue,
                            onTap: () => Get.to(() => const SellerVerificationScreen()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Users',
                            count: stats['total_users'] ?? 0,
                            icon: Icons.people_outlined,
                            color: Colors.green,
                            onTap: () => Get.to(() => const UserManagementScreen()),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),

              const SizedBox(height: 24),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              _ActionButton(
                icon: Icons.approval,
                title: 'Book Approvals',
                subtitle: 'Review pending book listings',
                onTap: () => Get.to(() => const AdminBooksScreen()),
              ),
              const SizedBox(height: 8),

              _ActionButton(
                icon: Icons.message,
                title: 'User Complaints',
                subtitle: 'Handle user complaints and issues',
                onTap: () => Get.to(() => const AdminReportsScreen()),
              ),
              const SizedBox(height: 8),

              _ActionButton(
                icon: Icons.verified,
                title: 'Seller Verifications',
                subtitle: 'Verify trusted sellers',
                onTap: () => Get.to(() => const SellerVerificationScreen()),
              ),
              const SizedBox(height: 8),

              _ActionButton(
                icon: Icons.manage_accounts,
                title: 'User Management',
                subtitle: 'Manage user roles and permissions',
                onTap: () => Get.to(() => const UserManagementScreen()),
              ),
            ],
          ),
        ),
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
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.colorPrimary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
