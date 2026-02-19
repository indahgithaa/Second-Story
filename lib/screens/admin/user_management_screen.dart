import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin/admin_controller.dart';
import '../../services/auth/models/user_role.dart';
import '../../styles/app_colors.dart';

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
              return _UserCard(user: user, controller: controller);
            },
          ),
        );
      }),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final AdminController controller;

  const _UserCard({
    required this.user,
    required this.controller,
  });

  Color _getRoleColor(String role) {
    switch (role) {
      case 'super_admin':
        return Colors.purple;
      case 'admin':
        return Colors.red;
      case 'seller':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'super_admin':
      case 'admin':
        return Icons.admin_panel_settings;
      case 'seller':
        return Icons.store;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = user['role'] ?? 'buyer';
    final isTrustedSeller = user['isTrustedSeller'] ?? false;
    final username = user['username'] ?? 'Unknown';
    final email = user['email'] ?? '';
    final uid = user['uid'] ?? '';

    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(role).withOpacity(0.2),
          child: Icon(
            _getRoleIcon(role),
            color: _getRoleColor(role),
          ),
        ),
        title: Text(
          username,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(email),
            const SizedBox(height: 4),
            Row(
              children: [
                Chip(
                  label: Text(
                    UserRole.fromString(role).displayName,
                    style: const TextStyle(fontSize: 11),
                  ),
                  backgroundColor: _getRoleColor(role).withOpacity(0.1),
                  labelStyle: TextStyle(color: _getRoleColor(role)),
                  visualDensity: VisualDensity.compact,
                ),
                if (isTrustedSeller) ...[
                  const SizedBox(width: 8),
                  const Chip(
                    label: Text('Trusted Seller', style: TextStyle(fontSize: 11)),
                    backgroundColor: Color(0xFFFFD700),
                    labelStyle: TextStyle(color: Colors.black87),
                    avatar: Icon(Icons.verified, size: 16, color: Colors.black87),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User ID: $uid',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Promote User To:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: UserRole.values
                      .where((r) => r.value != role)
                      .map((newRole) => OutlinedButton.icon(
                            onPressed: () => _showPromoteDialog(
                              context,
                              uid,
                              username,
                              newRole,
                            ),
                            icon: Icon(
                              _getRoleIcon(newRole.value),
                              size: 16,
                            ),
                            label: Text(newRole.displayName),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _getRoleColor(newRole.value),
                            ),
                          ))
                      .toList(),
                ),
                if (role != 'buyer') ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showDemoteDialog(context, uid, username),
                      icon: const Icon(Icons.arrow_downward),
                      label: const Text('Demote to Buyer'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPromoteDialog(
    BuildContext context,
    String userId,
    String username,
    UserRole newRole,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Promote User'),
        content: Text(
          'Are you sure you want to promote "$username" to ${newRole.displayName}?\n\n'
          'This will change their permissions immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.promoteUser(userId, newRole);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
            ),
            child: const Text('Promote'),
          ),
        ],
      ),
    );
  }

  void _showDemoteDialog(
    BuildContext context,
    String userId,
    String username,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demote User'),
        content: Text(
          'Are you sure you want to demote "$username" to Buyer?\n\n'
          'They will lose all admin/seller privileges.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.demoteUser(userId);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Demote'),
          ),
        ],
      ),
    );
  }
}
