import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/dashboard/admin_controller.dart';
import 'package:second_story/services/shared/auth/models/user_role.dart';
import 'package:second_story/styles/app_colors.dart';
import 'widgets/user_management_user_card.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final controller = Get.find<AdminController>();
  String? roleFilter;

  @override
  void initState() {
    super.initState();
    controller.loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (role) {
              setState(() => roleFilter = role);
              controller.loadUsers(role: role);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All Users'),
              ),
              ...UserRole.values.map((role) => PopupMenuItem(
                value: role.value,
                child: Text(role.displayName),
              )),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingUsers.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.users.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No users found',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadUsers(role: roleFilter),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final user = controller.users[index];
              return UserManagementUserCard(user: user, controller: controller);
            },
          ),
        );
      }),
    );
  }
}
