import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? hint;
  final bool showTextField;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;
  final VoidCallback? onCancel;
  final Function(String?)? onConfirm;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.hint,
    this.showTextField = false,
    this.confirmText = 'Konfirmasi',
    this.cancelText = 'Batal',
    this.confirmColor = AppColors.colorPrimary,
    this.onCancel,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final textController = TextEditingController();

    return AlertDialog(
      backgroundColor: AppColors.colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      title: Text(
        title,
        style: TextStyles.primary16Semibold,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyles.dark14Regular,
          ),
          if (showTextField) ...[
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: textController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyles.grey12Regular,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorPrimary),
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (onCancel != null) {
              onCancel!();
            } else {
              Get.back();
            }
          },
          child: Text(
            cancelText,
            style: TextStyles.grey14Regular,
          ),
        ),
        ElevatedButton(
          onPressed: () {
            if (showTextField) {
              final text = textController.text.trim();
              if (text.isEmpty) {
                Get.snackbar(
                  'Perhatian',
                  'Field ini harus diisi',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.colorRed,
                  colorText: AppColors.colorWhite,
                );
                return;
              }
              if (onConfirm != null) {
                onConfirm!(text);
              }
            } else {
              if (onConfirm != null) {
                onConfirm!(null);
              }
            }
            Get.back();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: AppColors.colorWhite,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: AppSpacing.s,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
          child: Text(
            confirmText,
            style: TextStyles.white14Bold,
          ),
        ),
      ],
    );
  }
}

/// Helper function to show confirmation dialog
void showConfirmationDialog({
  required String title,
  required String message,
  String? hint,
  bool showTextField = false,
  String confirmText = 'Konfirmasi',
  String cancelText = 'Batal',
  Color confirmColor = AppColors.colorPrimary,
  VoidCallback? onCancel,
  Function(String?)? onConfirm,
}) {
  Get.dialog(
    ConfirmationDialog(
      title: title,
      message: message,
      hint: hint,
      showTextField: showTextField,
      confirmText: confirmText,
      cancelText: cancelText,
      confirmColor: confirmColor,
      onCancel: onCancel,
      onConfirm: onConfirm,
    ),
  );
}
