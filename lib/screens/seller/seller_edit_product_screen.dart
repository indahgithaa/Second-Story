import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/seller/edit_product_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class SellerEditProductScreen extends StatelessWidget {
  const SellerEditProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditProductController());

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
          scrolledUnderElevation: 0,
          shadowColor: AppColors.colorTransparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Edit Buku', style: TextStyles.dark18Semibold),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty && controller.title.value.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
                    const SizedBox(height: AppSpacing.m),
                    Text(controller.errorMessage.value, style: TextStyles.dark16Regular, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.m),
                    ElevatedButton(
                      onPressed: () => controller.loadProduct(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                      ),
                      child: Text('Coba Lagi', style: TextStyles.white14SemiBold),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              if (!controller.canEdit)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.m),
                  color: AppColors.colorAmber.withOpacity(0.15),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.colorAmber, size: 20),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'Buku yang sudah aktif (di-acc admin) tidak dapat diedit',
                          style: TextStyles.dark12Regular.copyWith(color: AppColors.colorAmber),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: _buildForm(controller),
                ),
              ),
            ],
          );
        }),
        bottomNavigationBar: Obx(() {
          if (controller.isLoading.value || !controller.canEdit) {
            return const SizedBox.shrink();
          }

          return Container(
            decoration: BoxDecoration(
              color: AppColors.colorWhite,
              boxShadow: [
                BoxShadow(
                  color: AppColors.colorBlack.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () async {
                          final success = await controller.submitEdit();
                          if (success) {
                            Get.back(result: true);
                            Get.snackbar(
                              'Berhasil',
                              'Buku berhasil diperbarui',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: AppColors.colorGreen,
                              colorText: AppColors.colorWhite,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.colorPrimary,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.colorWhite),
                        )
                      : Text('Simpan Perubahan', style: TextStyles.white14SemiBold),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildForm(EditProductController controller) {
    final enabled = controller.canEdit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Foto Buku', required: true),
        const SizedBox(height: 10),
        Obx(() => _buildImageUpload(controller, enabled)),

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
          ? (_, {required currentLength, required isFocused, maxLength}) => null
          : null,
      decoration: _inputDecoration(hint).copyWith(
        suffixText: suffixText,
        filled: !enabled,
        fillColor: !enabled ? AppColors.colorLightGrey.withOpacity(0.3) : null,
      ),
    );
  }

  Widget _buildImageUpload(EditProductController controller, bool enabled) {
    return Column(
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

  void _showImageSourceDialog(EditProductController controller) {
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
}
