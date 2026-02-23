import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/edit_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'seller_edit_product_image_upload.dart';

class SellerEditProductForm extends StatelessWidget {
  final EditProductController controller;
  final bool enabled;

  const SellerEditProductForm({
    super.key,
    required this.controller,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Foto Buku', required: true),
        const SizedBox(height: 10),
        Obx(() => SellerEditProductImageUpload(controller: controller, enabled: enabled)),

        const SizedBox(height: 10),

        _buildLabel('Judul Buku', required: true),
        const SizedBox(height: 10),
        _buildTextField(
          initialValue: controller.title.value,
          onChanged: controller.updateTitle,
          hint: 'Masukkan Judul Buku',
          enabled: enabled,
          maxLength: 255,
        ),

        const SizedBox(height: 10),

        _buildLabel('Penulis', required: true),
        const SizedBox(height: 10),
        _buildTextField(
          initialValue: controller.author.value,
          onChanged: controller.updateAuthor,
          hint: 'Masukkan Nama Penulis',
          enabled: enabled,
        ),

        const SizedBox(height: 10),

        _buildLabel('Deskripsi Buku', required: false),
        const SizedBox(height: 10),
        _buildTextField(
          initialValue: controller.description.value,
          onChanged: controller.updateDescription,
          hint: 'Masukkan Deskripsi Buku',
          enabled: enabled,
          maxLines: 4,
          maxLength: 3000,
        ),

        const SizedBox(height: 10),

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
                    enabled: enabled,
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
                    enabled: enabled,
                  )),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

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
            enabled: enabled,
          );
        }),

        const SizedBox(height: 10),

        _buildLabel('Harga', required: true),
        const SizedBox(height: 10),
        _buildTextField(
          initialValue: controller.priceText.value,
          onChanged: controller.updatePrice,
          hint: 'Masukkan Harga',
          enabled: enabled,
          keyboardType: TextInputType.number,
        ),

        const SizedBox(height: 10),

        _buildLabel('Halaman Buku', required: true),
        const SizedBox(height: 10),
        _buildTextField(
          initialValue: controller.pagesText.value,
          onChanged: controller.updatePages,
          hint: 'Masukkan jumlah halaman',
          enabled: enabled,
          keyboardType: TextInputType.number,
          suffixText: 'hal',
        ),

        const SizedBox(height: AppSpacing.m),

        Obx(() {
          if (controller.errorMessage.value.isNotEmpty) {
            return Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorRedShade50,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Text(
                controller.errorMessage.value,
                style: TextStyles.dark12Regular.copyWith(color: AppColors.colorRedShade700),
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        const SizedBox(height: AppSpacing.l),
      ],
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
              style: TextStyles.dark14Semibold.copyWith(color: AppColors.colorRed),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String initialValue,
    required Function(String) onChanged,
    required String hint,
    bool enabled = true,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? suffixText,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      buildCounter: maxLength != null
          ? (_, {required currentLength, required isFocused, maxLength}) {
              return Text('$currentLength/$maxLength', style: TextStyles.grey12Regular);
            }
          : null,
      decoration: _inputDecoration(hint).copyWith(
        suffixText: suffixText,
        filled: !enabled,
        fillColor: !enabled ? AppColors.colorLightGrey.withOpacity(0.3) : null,
      ),
    );
  }

  Widget _buildDropdown(String value, List<String> items, String hint, Function(String) onChanged, {bool enabled = true}) {
    return DropdownButtonFormField<String>(
      value: value.isEmpty ? null : value,
      style: TextStyles.dark14Regular,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyles.lightGrey14Regular,
        filled: !enabled,
        fillColor: !enabled ? AppColors.colorLightGrey.withOpacity(0.3) : null,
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.colorLightGrey),
        ),
      ),
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(item, style: TextStyles.dark14Regular),
      )).toList(),
      onChanged: enabled ? (v) => v != null ? onChanged(v) : null : null,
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
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.colorLightGrey),
      ),
    );
  }
}
