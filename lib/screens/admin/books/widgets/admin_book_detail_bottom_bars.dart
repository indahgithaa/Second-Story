import 'package:flutter/material.dart';
import 'package:second_story/components/dialog/confirmation_dialog.dart';
import 'package:second_story/components/modal/text_input_modal.dart';
import 'package:second_story/controllers/admin/books/admin_book_detail_controller.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AdminBookDetailApprovalBar extends StatelessWidget {
  final AdminBookDetailController controller;
  final BookModel book;

  const AdminBookDetailApprovalBar({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => showTextInputModal(
                  title: 'Tolak Buku',
                  hint: 'Contoh: Gambar buku tidak jelas, deskripsi kurang lengkap, dll.',
                  confirmText: 'Tolak',
                  confirmColor: AppColors.colorRed,
                  required: true,
                  onConfirm: (reason) => controller.rejectBook(reason),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorRed,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: Text(
                  'Tolak Buku',
                  style: TextStyles.white14Bold,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: ElevatedButton(
                onPressed: () => showConfirmationDialog(
                  title: 'Setujui Buku',
                  message: 'Apakah Anda yakin ingin menyetujui buku ini?',
                  confirmText: 'Setujui',
                  confirmColor: AppColors.colorGreen,
                  onConfirm: (_) => controller.approveBook(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: Text(
                  'Setujui Buku',
                  style: TextStyles.white14Bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminBookDetailCancelApprovalBar extends StatelessWidget {
  final AdminBookDetailController controller;
  final BookModel book;

  const AdminBookDetailCancelApprovalBar({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => showConfirmationDialog(
            title: 'Batalkan Persetujuan',
            message: 'Apakah Anda yakin ingin membatalkan persetujuan buku ini?',
            confirmText: 'Hapus',
            confirmColor: AppColors.colorPrimary,
            onConfirm: (_) => controller.cancelApproval(),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
          child: Text(
            'Batalkan Persetujuan',
            style: TextStyles.white14Bold,
          ),
        ),
      ),
    );
  }
}

class AdminBookDetailCancelRejectionBar extends StatelessWidget {
  final AdminBookDetailController controller;
  final BookModel book;

  const AdminBookDetailCancelRejectionBar({
    super.key,
    required this.controller,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => showConfirmationDialog(
            title: 'Batalkan Penolakan',
            message: 'Apakah Anda yakin ingin membatalkan penolakan buku ini? Buku akan kembali ke status Menunggu Persetujuan.',
            confirmText: 'Batalkan Penolakan',
            confirmColor: AppColors.colorOrange,
            onConfirm: (_) => controller.cancelRejection(),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorOrange,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
          child: Text(
            'Batalkan Penolakan',
            style: TextStyles.white14Bold,
          ),
        ),
      ),
    );
  }
}
