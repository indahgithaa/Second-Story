import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/admin/seller_verification_controller.dart';
import '../../services/admin/models/seller_verification_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class AdminSellersScreen extends StatelessWidget {
  const AdminSellersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerVerificationController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(controller),
              _buildFilterTabs(controller),
              Expanded(
                child: _buildSellersList(controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(SellerVerificationController controller) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Seller',
                      style: TextStyles.white24Bold,
                    ),
                    const SizedBox(height: 4),
                    Obx(() => Text(
                          '${controller.verifications.length} Verifikasi',
                          style: TextStyles.white14Regular.copyWith(
                            color: AppColors.colorWhite.withOpacity(0.9),
                          ),
                        )),
                  ],
                ),
                IconButton(
                  onPressed: controller.refresh,
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.colorWhite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(SellerVerificationController controller) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Obx(() => Row(
            children: [
              Expanded(
                child: _TabButton(
                  label: 'Pending',
                  count: controller.pendingCount,
                  isSelected: controller.selectedTab.value == VerificationTab.pending,
                  onTap: () => controller.setTab(VerificationTab.pending),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: _TabButton(
                  label: 'Approved',
                  count: controller.approvedCount,
                  isSelected: controller.selectedTab.value == VerificationTab.approved,
                  onTap: () => controller.setTab(VerificationTab.approved),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: _TabButton(
                  label: 'Rejected',
                  count: controller.rejectedCount,
                  isSelected: controller.selectedTab.value == VerificationTab.rejected,
                  onTap: () => controller.setTab(VerificationTab.rejected),
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildSellersList(SellerVerificationController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredVerifications.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.store_outlined,
                size: 64,
                color: AppColors.colorGrey.withOpacity(0.5),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Tidak ada seller',
                style: TextStyles.grey14Regular,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.m),
          itemCount: controller.filteredVerifications.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
          itemBuilder: (context, index) {
            final verification = controller.filteredVerifications[index];
            return _SellerCard(
              verification: verification,
              controller: controller,
            );
          },
        ),
      );
    });
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.colorPrimary : AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyles.dark16Bold.copyWith(
                color: isSelected ? AppColors.colorWhite : AppColors.colorDark,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyles.grey12Regular.copyWith(
                color: isSelected
                    ? AppColors.colorWhite.withOpacity(0.9)
                    : AppColors.colorGrey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellerCard extends StatelessWidget {
  final SellerVerificationRequest verification;
  final SellerVerificationController controller;

  const _SellerCard({
    required this.verification,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(AppSpacing.m),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            0,
            AppSpacing.m,
            AppSpacing.m,
          ),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.colorPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.store,
              color: AppColors.colorPrimary,
            ),
          ),
          title: Text(
            verification.fullName,
            style: TextStyles.dark14Bold,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                verification.userEmail,
                style: TextStyles.grey12Regular,
              ),
              const SizedBox(height: 6),
              _buildStatusBadge(verification.status.value),
            ],
          ),
          children: [
            const Divider(),
            const SizedBox(height: AppSpacing.s),
            _buildInfoSection(verification),
            if (verification.status.isPending) ...[
              const SizedBox(height: AppSpacing.m),
              _buildActionButtons(context, verification),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'approved':
        color = AppColors.colorGreen;
        label = 'Disetujui';
        icon = Icons.check_circle;
        break;
      case 'rejected':
        color = AppColors.colorRed;
        label = 'Ditolak';
        icon = Icons.cancel;
        break;
      case 'pending':
      default:
        color = AppColors.colorOrange;
        label = 'Pending';
        icon = Icons.schedule;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(SellerVerificationRequest verification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InfoRow(
          icon: Icons.phone,
          label: 'Telepon',
          value: verification.phoneNumber,
        ),
        const SizedBox(height: AppSpacing.s),
        _InfoRow(
          icon: Icons.location_on,
          label: 'Alamat',
          value: verification.address,
        ),
        const SizedBox(height: AppSpacing.s),
        _InfoRow(
          icon: Icons.calendar_today,
          label: 'Tanggal Pengajuan',
          value: _formatDate(verification.createdAt),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, SellerVerificationRequest verification) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showRejectDialog(context, verification.id),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Tolak'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.approveVerification(verification.id),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Setujui'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorGreen,
              foregroundColor: AppColors.colorWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context, String verificationId) {
    final reasonController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Tolak Verifikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Berikan alasan penolakan:'),
            const SizedBox(height: AppSpacing.s),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Alasan penolakan...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                Get.snackbar('Error', 'Alasan penolakan harus diisi');
                return;
              }
              controller.rejectVerification(verificationId, reasonController.text.trim());
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorRed,
              foregroundColor: AppColors.colorWhite,
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.colorGrey,
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyles.grey12Regular.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyles.dark14Regular.copyWith(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum VerificationTab {
  pending,
  approved,
  rejected,
}
