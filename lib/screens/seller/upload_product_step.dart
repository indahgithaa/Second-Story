import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/seller/add_product_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class UploadProductStep extends StatelessWidget {
  const UploadProductStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddProductController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Upload Buku', style: TextStyles.dark18SemiBold),
          const SizedBox(height: AppSpacing.xs),
          Text('Upload buku pertama ke tokomu', style: TextStyles.grey14Regular),
          const SizedBox(height: AppSpacing.l),

          // Product Images
          _buildLabel('Foto Buku', required: true),
          const SizedBox(height: 10),
          Obx(() => _buildImageUpload(controller)),

          const SizedBox(height: 10),

          // Title
          _buildLabel('Judul Buku', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateTitle,
            decoration: _inputDecoration('Masukkan Judul Buku', '0/255'),
            maxLength: 255,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          ),

          const SizedBox(height: 10),

          // Author
          _buildLabel('Penulis', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateAuthor,
            decoration: _inputDecoration('Masukkan Nama Penulis'),
          ),

          const SizedBox(height: 10),

          // Description
          _buildLabel('Deskripsi Buku', required: false),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateDescription,
            decoration: _inputDecoration('Masukkan Deskripsi Buku', '0/3000'),
            maxLines: 4,
            maxLength: 3000,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          ),

          const SizedBox(height: 10),

          // Book Type & Genre
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Kategori', required: false),
                    const SizedBox(height: 10),
                    Obx(() => _buildDropdown(
                      controller.selectedBookType.value,
                      controller.bookTypes,
                      'Pilih Kategori',
                      controller.selectBookType,
                    )),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Genre', required: false),
                    const SizedBox(height: 10),
                    Obx(() => _buildDropdown(
                      controller.selectedGenre.value,
                      controller.genres,
                      'Pilih Genre',
                      controller.selectGenre,
                    )),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Condition & Usage Duration
          _buildLabel('Kondisi Buku', required: true),
          const SizedBox(height: 10),
          Obx(() {
            String conditionValue = '';
            if (controller.selectedCondition.value.isNotEmpty) {
              try {
                conditionValue = controller.conditions
                    .firstWhere((e) => e['value'] == controller.selectedCondition.value)['label']!;
              } catch (e) {
                conditionValue = '';
              }
            }
            return _buildDropdown(
              conditionValue,
              controller.conditions.map((e) => e['label']!).toList(),
              'Pilih Kondisi',
              (value) {
                final condition = controller.conditions.firstWhere((e) => e['label'] == value);
                controller.selectCondition(condition['value']!);
              },
            );
          }),

          const SizedBox(height: 10),

          _buildLabel('Lama Pemakaian Buku', required: true),
          const SizedBox(height: 10),
          Obx(() {
            String durationValue = '';
            if (controller.selectedUsageDuration.value.isNotEmpty) {
              try {
                durationValue = controller.usageDurations
                    .firstWhere((e) => e['value'] == controller.selectedUsageDuration.value)['label']!;
              } catch (e) {
                durationValue = '';
              }
            }
            return _buildDropdown(
              durationValue,
              controller.usageDurations.map((e) => e['label']!).toList(),
              'Pilih Durasi',
              (value) {
                final duration = controller.usageDurations.firstWhere((e) => e['label'] == value);
                controller.selectUsageDuration(duration['value']!);
              },
            );
          }),

          const SizedBox(height: 10),

          // Price & Weight
          _buildLabel('Harga', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updatePrice,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Masukkan Harga'),
          ),

          const SizedBox(height: 10),

          _buildLabel('Berat Buku', required: false),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateWeight,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('300 g').copyWith(
              suffixText: 'g',
            ),
          ),

          const SizedBox(height: AppSpacing.m),

          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyles.dark12Regular.copyWith(color: Colors.red.shade700),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyles.dark14Semibold,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyles.dark14Semibold.copyWith(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget _buildImageUpload(AddProductController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            ...controller.productImages.asMap().entries.map((entry) {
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
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: () => controller.removeProductImage(entry.key),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              );
            }),
            if (controller.productImages.length < 9)
              InkWell(
                onTap: () => _showImageSourceDialog(controller),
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
    );
  }

  Widget _buildDropdown(String value, List<String> items, String hint, Function(String) onChanged) {
    return DropdownButtonFormField<String>(
      value: value.isEmpty ? null : value,
      style: TextStyles.dark14Regular,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyles.lightGrey14Regular,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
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
          borderSide: const BorderSide(color: AppColors.colorPrimary),
        ),
      ),
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(item, style: TextStyles.dark14Regular),
      )).toList(),
      onChanged: (v) => v != null ? onChanged(v) : null,
    );
  }

  InputDecoration _inputDecoration(String hint, [String? suffix]) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyles.lightGrey14Regular,
      suffixText: suffix,
      suffixStyle: TextStyles.grey12Regular,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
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
        borderSide: const BorderSide(color: AppColors.colorPrimary),
      ),
    );
  }

  void _showImageSourceDialog(AddProductController controller) {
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
                controller.addProductImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.colorPrimary),
              title: Text('Kamera', style: TextStyles.dark14Regular),
              onTap: () {
                Get.back();
                controller.takeProductPhoto();
              },
            ),
          ],
        ),
      ),
    );
  }
}
