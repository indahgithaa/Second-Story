import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/report/report_controller.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class ReportBookScreen extends StatelessWidget {
  const ReportBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReportController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorDark),
            onPressed: () => Get.back(),
          ),
          title: Text('Laporkan', style: TextStyles.dark16Semibold),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBookInfoCard(controller),
              const SizedBox(height: AppSpacing.s),
              _buildReportForm(controller),
            ],
          ),
        ),
        bottomNavigationBar: _buildSubmitButton(controller),
      ),
    );
  }

  Widget _buildBookInfoCard(ReportController controller) {
    final book = controller.bookInfo;
    if (book == null) return const SizedBox.shrink();

    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.colorBackground,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              image: book.coverImageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(book.coverImageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: book.coverImageUrl == null
                ? const Icon(Icons.book, color: AppColors.colorGrey, size: 24)
                : null,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: TextStyles.dark14Semibold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  FormatterUtil.formatPrice(book.price),
                  style: TextStyles.primary14Semibold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(Icons.store, size: 14, color: AppColors.colorGrey),
                    const SizedBox(width: 4),
                    Text(
                      book.sellerName,
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportForm(ReportController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jelaskan laporan Anda', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          TextField(
            onChanged: (value) => controller.description.value = value,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'Tuliskan alasan laporan Anda secara detail...',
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
              contentPadding: const EdgeInsets.all(AppSpacing.m),
            ),
            style: TextStyles.dark14Regular,
          ),
          const SizedBox(height: AppSpacing.m),
          Text('Lampiran (maks. 5 gambar)', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          Obx(() => _buildAttachmentGrid(controller)),
        ],
      ),
    );
  }

  Widget _buildAttachmentGrid(ReportController controller) {
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        ...controller.attachments.asMap().entries.map((entry) {
          return Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  image: DecorationImage(
                    image: FileImage(File(entry.value.path)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () => controller.removeAttachment(entry.key),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.colorRed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 14, color: AppColors.colorWhite),
                  ),
                ),
              ),
            ],
          );
        }),
        if (controller.attachments.length < ReportController.maxAttachments)
          GestureDetector(
            onTap: () => controller.pickImages(),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: AppColors.colorLightGrey, style: BorderStyle.solid),
                color: AppColors.colorBackground,
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: AppColors.colorGrey, size: 24),
                  SizedBox(height: 2),
                  Text('Tambah', style: TextStyle(fontSize: 10, color: AppColors.colorGrey)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton(ReportController controller) {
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
      child: Obx(() => CustomButtonPrimary(
        text: 'Kirim Laporan',
        onPressed: controller.submitBookReport,
        isLoading: controller.isSubmitting.value,
      )),
    );
  }
}
