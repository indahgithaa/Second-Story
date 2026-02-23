import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/report/report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ReportDetailReplyInput extends StatelessWidget {
  final ReportController controller;
  final TextEditingController replyTextController;
  final String reportId;

  const ReportDetailReplyInput({
    super.key,
    required this.controller,
    required this.replyTextController,
    required this.reportId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(() {
            if (controller.replyAttachments.isEmpty) return const SizedBox.shrink();
            return SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.replyAttachments.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          image: DecorationImage(
                            image: FileImage(File(controller.replyAttachments[index].path)),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => controller.removeReplyAttachment(index),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(color: AppColors.colorRed, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 12, color: AppColors.colorWhite),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          }),
          Obx(() => controller.replyAttachments.isNotEmpty
              ? const SizedBox(height: AppSpacing.s)
              : const SizedBox.shrink()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => controller.pickReplyImages(),
                icon: const Icon(Icons.attach_file, color: AppColors.colorPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: TextField(
                  controller: replyTextController,
                  onChanged: (v) => controller.replyMessage.value = v,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Tulis balasan...',
                    hintStyle: TextStyles.coolGrey14Regular,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorLightGrey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorLightGrey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorPrimary, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
                    isDense: true,
                  ),
                  style: TextStyles.dark14Regular,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Obx(() => IconButton(
                onPressed: controller.isSendingReply.value
                    ? null
                    : () {
                        controller.sendReply(reportId);
                        replyTextController.clear();
                      },
                icon: controller.isSendingReply.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send, color: AppColors.colorPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              )),
            ],
          ),
        ],
      ),
    );
  }
}

class ReportDetailCancelButton extends StatelessWidget {
  final ReportModel report;
  final ReportController controller;

  const ReportDetailCancelButton({
    super.key,
    required this.report,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () => _showCancelDialog(),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.colorRed,
            side: const BorderSide(color: AppColors.colorRed),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
          ),
          child: const Text('Batalkan Laporan', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  void _showCancelDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.colorOrange, size: 48),
              const SizedBox(height: AppSpacing.m),
              Text('Batalkan Laporan?', style: TextStyles.dark18Semibold, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.s),
              Text('Laporan yang dibatalkan akan dihapus dan tidak dapat dikembalikan', style: TextStyles.grey14Regular, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorGrey,
                        side: const BorderSide(color: AppColors.colorLightGrey),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                      ),
                      child: Text('Tidak', style: TextStyles.grey14Regular),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.cancelReport(report.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorRed,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                      ),
                      child: Text('Ya, Batalkan', style: TextStyles.white14SemiBold),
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
