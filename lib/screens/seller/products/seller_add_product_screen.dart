import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/add_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/seller_add_product_form_fields.dart';
import 'widgets/seller_add_product_image_upload.dart';

class SellerAddProductScreen extends StatelessWidget {
  const SellerAddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddProductController());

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
          title: Text('Tambah Buku', style: TextStyles.dark18Semibold),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Upload Buku Baru', style: TextStyles.dark18SemiBold),
              const SizedBox(height: AppSpacing.xs),
              Text('Tambahkan buku ke etalase tokomu', style: TextStyles.grey14Regular),
              const SizedBox(height: AppSpacing.l),

              buildAddProductLabel('Foto Buku', required: true),
              const SizedBox(height: 10),
              Obx(() => SellerAddProductImageUpload(controller: controller)),

              const SizedBox(height: 10),

              buildAddProductLabel('Judul Buku', required: true),
              const SizedBox(height: 10),
              TextField(
                onChanged: controller.updateTitle,
                decoration: addProductInputDecoration('Masukkan Judul Buku'),
                maxLength: 255,
                buildCounter: (_, {required currentLength, required isFocused, maxLength}) {
                  return Text('$currentLength/$maxLength', style: TextStyles.grey12Regular);
                },
              ),

              const SizedBox(height: 10),

              buildAddProductLabel('Penulis', required: true),
              const SizedBox(height: 10),
              TextField(
                onChanged: controller.updateAuthor,
                decoration: addProductInputDecoration('Masukkan Nama Penulis'),
              ),

              const SizedBox(height: 10),

              buildAddProductLabel('Deskripsi Buku', required: false),
              const SizedBox(height: 10),
              TextField(
                onChanged: controller.updateDescription,
                decoration: addProductInputDecoration('Masukkan Deskripsi Buku'),
                maxLines: 4,
                maxLength: 3000,
                buildCounter: (_, {required currentLength, required isFocused, maxLength}) {
                  return Text('$currentLength/$maxLength', style: TextStyles.grey12Regular);
                },
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildAddProductLabel('Kategori', required: false),
                        const SizedBox(height: 10),
                        Obx(() => buildAddProductDropdown(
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
                        buildAddProductLabel('Genre', required: false),
                        const SizedBox(height: 10),
                        Obx(() => buildAddProductDropdown(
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

              buildAddProductLabel('Kondisi Buku', required: true),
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
                return buildAddProductDropdown(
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

              buildAddProductLabel('Harga', required: true),
              const SizedBox(height: 10),
              TextField(
                onChanged: controller.updatePrice,
                keyboardType: TextInputType.number,
                decoration: addProductInputDecoration('Masukkan Harga'),
              ),

              const SizedBox(height: 10),

              buildAddProductLabel('Halaman Buku', required: true),
              const SizedBox(height: 10),
              TextField(
                onChanged: controller.updatePages,
                keyboardType: TextInputType.number,
                decoration: addProductInputDecoration('Masukkan jumlah halaman').copyWith(
                  suffixText: 'hal',
                ),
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
          ),
        ),
        bottomNavigationBar: Container(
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
              child: Obx(() => ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                        final success = await controller.submitProduct();
                        if (success) {
                          Get.back(result: true);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorPrimary,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
                child: controller.isLoading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.colorWhite,
                        ),
                      )
                    : Text('Tambah Buku', style: TextStyles.white14SemiBold),
              )),
            ),
          ),
        ),
      ),
    );
  }
}
