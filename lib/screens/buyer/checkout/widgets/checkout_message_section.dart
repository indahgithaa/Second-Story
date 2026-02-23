import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class CheckoutMessageSection extends StatelessWidget {
  final CheckoutController controller;

  const CheckoutMessageSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final message = controller.messageForSeller.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: InkWell(
          onTap: () {
            _showMessageDialog();
          },
          child: Row(
            children: [
              Expanded(
                child: message.isEmpty
                    ? Text(
                        'Pesan untuk Penjual',
                        style: TextStyles.dark14Regular,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pesan untuk Penjual',
                            style: TextStyles.dark14Regular,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            message,
                            style: TextStyles.grey12Regular,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
              ),
              Text(
                message.isEmpty ? 'Tinggalkan Pesan' : '',
                style: TextStyles.grey12Regular,
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
            ],
          ),
        ),
      );
    });
  }

  void _showMessageDialog() {
    final textController = TextEditingController(text: controller.messageForSeller.value);

    Get.dialog(
      Dialog(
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
                'Pesan untuk Penjual',
                style: TextStyles.dark18Semibold,
              ),
              const SizedBox(height: AppSpacing.m),
              TextField(
                controller: textController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan untuk penjual...',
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
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.colorPrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      ),
                      child: Text('Batal', style: TextStyles.primary14Semibold),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.updateMessageForSeller(textController.text);
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      ),
                      child: Text('Simpan', style: TextStyles.white14Bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
