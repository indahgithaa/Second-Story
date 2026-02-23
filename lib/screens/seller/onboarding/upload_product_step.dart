import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/add_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/upload_product_form_fields.dart';
import 'widgets/upload_product_image_upload.dart';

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


          buildUploadProductLabel('Foto Buku', required: true),
          const SizedBox(height: 10),
          Obx(() => UploadProductImageUpload(controller: controller)),

          const SizedBox(height: 10),


          buildUploadProductLabel('Judul Buku', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateTitle,
            decoration: uploadProductInputDecoration('Masukkan Judul Buku'),
            maxLength: 255,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) {
              return Text('$currentLength/$maxLength', style: TextStyles.grey12Regular);
            },
          ),

          const SizedBox(height: 10),


          buildUploadProductLabel('Penulis', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateAuthor,
            decoration: uploadProductInputDecoration('Masukkan Nama Penulis'),
          ),

          const SizedBox(height: 10),


          buildUploadProductLabel('Deskripsi Buku', required: false),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updateDescription,
            decoration: uploadProductInputDecoration('Masukkan Deskripsi Buku'),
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
                    buildUploadProductLabel('Kategori', required: false),
                    const SizedBox(height: 10),
                    Obx(() => buildUploadProductDropdown(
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
                    buildUploadProductLabel('Genre', required: false),
                    const SizedBox(height: 10),
                    Obx(() => buildUploadProductDropdown(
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


          buildUploadProductLabel('Kondisi Buku', required: true),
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
            return buildUploadProductDropdown(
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


          buildUploadProductLabel('Harga', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updatePrice,
            keyboardType: TextInputType.number,
            decoration: uploadProductInputDecoration('Masukkan Harga'),
          ),

          const SizedBox(height: 10),

          buildUploadProductLabel('Jumlah Halaman', required: true),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.updatePages,
            keyboardType: TextInputType.number,
            decoration: uploadProductInputDecoration('Masukkan jumlah halaman').copyWith(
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
        ],
      ),
    );
  }
}
