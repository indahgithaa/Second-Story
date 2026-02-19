import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:second_story/services/admin/supabase_admin_service.dart';
import 'package:second_story/models/profile_model.dart';

class UserManagementController extends GetxController {
  final SupabaseAdminService _adminService = SupabaseAdminService();

  final RxList<ProfileModel> users = <ProfileModel>[].obs;
  final Rx<UserRole?> roleFilter = Rx<UserRole?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUsers();
  }

  Future<void> loadUsers() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _adminService.getAllUsers(
      filterByRole: roleFilter.value,
      filterByActive: true,
    );

    result.fold(
      (error) => errorMessage.value = error,
      (userList) => users.value = userList,
    );

    isLoading.value = false;
  }

  Future<void> searchUsers() async {
    if (searchQuery.value.isEmpty) {
      await loadUsers();
      return;
    }

    isLoading.value = true;
    final result = await _adminService.searchUsers(searchQuery.value);
    result.fold(
      (error) => errorMessage.value = error,
      (userList) => users.value = userList,
    );
    isLoading.value = false;
  }

  void setRoleFilter(UserRole? role) {
    roleFilter.value = role;
    loadUsers();
  }

  void showPromoteDialog(BuildContext context, ProfileModel user) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Promote ${user.fullName} to Admin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to promote this user to admin?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await promoteUser(user.id, reasonController.text);
            },
            child: const Text('Promote'),
          ),
        ],
      ),
    );
  }

  void showDemoteDialog(BuildContext context, ProfileModel user) {
    final reasonController = TextEditingController();
    UserRole selectedRole = UserRole.buyer;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Demote ${user.fullName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select new role for this user:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<UserRole>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: 'New Role',
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: UserRole.buyer,
                  child: Text('Buyer'),
                ),
                DropdownMenuItem(
                  value: UserRole.seller,
                  child: Text('Seller'),
                ),
              ],
              onChanged: (value) {
                if (value != null) selectedRole = value;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await demoteUser(user.id, selectedRole, reasonController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Demote'),
          ),
        ],
      ),
    );
  }

  Future<void> promoteUser(String userId, String? reason) async {
    isLoading.value = true;
    final result = await _adminService.promoteUserToAdmin(
      userId: userId,
      reason: reason,
    );

    result.fold(
      (error) {
        Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
      },
      (response) {
        Get.snackbar(
          'Success',
          'User promoted to admin',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadUsers();
      },
    );
    isLoading.value = false;
  }

  Future<void> demoteUser(String userId, UserRole newRole, String? reason) async {
    isLoading.value = true;
    final result = await _adminService.demoteAdminToUser(
      userId: userId,
      newRole: newRole,
      reason: reason,
    );

    result.fold(
      (error) {
        Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
      },
      (response) {
        Get.snackbar(
          'Success',
          'Admin demoted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadUsers();
      },
    );
    isLoading.value = false;
  }
}
