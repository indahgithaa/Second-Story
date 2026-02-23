import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/report/report_controller.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ReportIssueScreen extends StatelessWidget {
  const ReportIssueScreen({super.key});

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
          title: Text('Laporkan Masalah', style: TextStyles.dark16Semibold),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategorySection(controller),
              const SizedBox(height: AppSpacing.s),
              _buildTopicSection(controller),
              const SizedBox(height: AppSpacing.s),
              _buildTitleSection(controller),
              const SizedBox(height: AppSpacing.s),
              _buildDescriptionSection(controller),
            ],
          ),
        ),
        bottomNavigationBar: _buildSubmitButton(controller),
      ),
    );
  }

  Widget _buildCategorySection(ReportController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kategori Masalah', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          Obx(() => SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: controller.categories.map((category) {
                final isSelected = controller.selectedCategory.value == category;
                return GestureDetector(
                  onTap: () => controller.selectedCategory.value = category,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.colorPrimary : AppColors.colorWhite,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(
                        color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
                      ),
                    ),
                    child: Text(
                      category,
                      style: isSelected
                          ? TextStyles.white14SemiBold
                          : TextStyles.dark14Regular,
                    ),
                  ),
                );
              }).toList(),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTopicSection(ReportController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Topik Masalah', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          Obx(() => SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: controller.topics.map((topic) {
                final isSelected = controller.selectedTopic.value == topic;
                return GestureDetector(
                  onTap: () => controller.selectedTopic.value = topic,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.colorPrimary : AppColors.colorWhite,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(
                        color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
                      ),
                    ),
                    child: Text(
                      topic,
                      style: isSelected
                          ? TextStyles.white14SemiBold
                          : TextStyles.dark14Regular,
                    ),
                  ),
                );
              }).toList(),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTitleSection(ReportController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Judul Laporan', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          TextField(
            onChanged: (value) => controller.title.value = value,
            decoration: InputDecoration(
              hintText: 'Masukkan judul laporan...',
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
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.m),
            ),
            style: TextStyles.dark14Regular,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(ReportController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Isi Laporan', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          TextField(
            onChanged: (value) => controller.description.value = value,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'Jelaskan masalah yang Anda alami secara detail...',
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
                border: Border.all(color: AppColors.colorLightGrey),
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
        onPressed: controller.submitComplaint,
        isLoading: controller.isSubmitting.value,
      )),
    );
  }
}
