import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class TextInputModal extends StatelessWidget {
  final String title;
  final String hint;
  final String? initialValue;
  final int maxLines;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;
  final Function(String) onConfirm;
  final VoidCallback? onCancel;
  final bool required;

  const TextInputModal({
    super.key,
    required this.title,
    required this.hint,
    this.initialValue,
    this.maxLines = 4,
    this.confirmText = 'Simpan',
    this.cancelText = 'Batal',
    this.confirmColor = AppColors.colorPrimary,
    required this.onConfirm,
    this.onCancel,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    final textController = TextEditingController(text: initialValue);

    return Dialog(
      backgroundColor: AppColors.colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyles.dark18Semibold,
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: textController,
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyles.grey14Regular,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorLightGrey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorLightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorPrimary, width: 2),
                ),
                contentPadding: const EdgeInsets.all(AppSpacing.m),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (onCancel != null) {
                        onCancel!();
                      } else {
                        Get.back();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.colorPrimary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                    ),
                    child: Text(cancelText, style: TextStyles.primary14Semibold),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final text = textController.text.trim();
                      if (required && text.isEmpty) {
                        Get.snackbar(
                          'Perhatian',
                          'Field ini harus diisi',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.colorRed,
                          colorText: AppColors.colorWhite,
                        );
                        return;
                      }
                      onConfirm(text);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                    ),
                    child: Text(confirmText, style: TextStyles.white14Bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper function to show text input modal
void showTextInputModal({
  required String title,
  required String hint,
  String? initialValue,
  int maxLines = 4,
  String confirmText = 'Simpan',
  String cancelText = 'Batal',
  Color confirmColor = AppColors.colorPrimary,
  required Function(String) onConfirm,
  VoidCallback? onCancel,
  bool required = false,
}) {
  Get.dialog(
    TextInputModal(
      title: title,
      hint: hint,
      initialValue: initialValue,
      maxLines: maxLines,
      confirmText: confirmText,
      cancelText: cancelText,
      confirmColor: confirmColor,
      onConfirm: onConfirm,
      onCancel: onCancel,
      required: required,
    ),
  );
}
