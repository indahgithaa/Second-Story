import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/edit_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/seller_edit_product_form.dart';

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
                  child: SellerEditProductForm(
                    controller: controller,
                    enabled: controller.canEdit,
                  ),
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
}
