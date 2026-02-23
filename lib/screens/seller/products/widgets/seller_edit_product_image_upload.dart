import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/edit_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerEditProductImageUpload extends StatelessWidget {
  final EditProductController controller;
  final bool enabled;

  const SellerEditProductImageUpload({
    super.key,
    required this.controller,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            ...controller.existingImageUrls.asMap().entries.map((entry) {
              return Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: AppColors.colorLightGrey),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      child: Image.network(
                        entry.value,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image,
                          color: AppColors.colorGrey,
                        ),
                      ),
                    ),
                  ),
                  if (enabled)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => controller.removeExistingImage(entry.key),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.colorBlack54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: AppColors.colorWhite, size: 14),
                        ),
                      ),
                    ),
                ],
              );
            }),
            ...controller.newImages.asMap().entries.map((entry) {
              return Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: AppColors.colorLightGrey),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      child: Image.file(
                        File(entry.value.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (enabled)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => controller.removeNewImage(entry.key),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.colorBlack54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: AppColors.colorWhite, size: 14),
                        ),
                      ),
                    ),
                ],
              );
            }),
            if (enabled && controller.canAddMoreImages)
              InkWell(
                onTap: () => showEditProductImageSourceDialog(controller),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: AppColors.colorLightGrey, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add, color: AppColors.colorPrimary),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Tambah Foto', style: TextStyles.primary12Regular, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Text('Minimal 4 foto (depan, belakang, samping buku)', style: TextStyles.grey12Regular),
      ],
    ));
  }
}

void showEditProductImageSourceDialog(EditProductController controller) {
  Get.dialog(
    AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
      title: Text('Pilih Sumber Gambar', style: TextStyles.dark16SemiBold),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppColors.colorPrimary),
            title: Text('Galeri', style: TextStyles.dark14Regular),
            onTap: () {
              Get.back();
              controller.pickMultipleImages();
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppColors.colorPrimary),
            title: Text('Kamera', style: TextStyles.dark14Regular),
            onTap: () {
              Get.back();
              controller.takeSinglePhoto();
            },
          ),
        ],
      ),
    ),
  );
}
