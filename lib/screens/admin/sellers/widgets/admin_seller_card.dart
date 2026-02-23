import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/sellers/seller_verification_controller.dart';
import 'package:second_story/services/shared/seller_verification/models/seller_verification_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AdminSellerCard extends StatelessWidget {
  final SellerVerificationRequest verification;
  final SellerVerificationController controller;

  const AdminSellerCard({
    super.key,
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
        AdminSellerInfoRow(
          icon: Icons.phone,
          label: 'Telepon',
          value: verification.phoneNumber,
        ),
        const SizedBox(height: AppSpacing.s),
        AdminSellerInfoRow(
          icon: Icons.location_on,
          label: 'Alamat',
          value: verification.address,
        ),
        const SizedBox(height: AppSpacing.s),
        AdminSellerInfoRow(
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

class AdminSellerInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const AdminSellerInfoRow({
    super.key,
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
