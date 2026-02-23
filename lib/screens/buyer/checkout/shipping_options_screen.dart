import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/shipping_options_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class ShippingOptionsScreen extends StatelessWidget {
  const ShippingOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShippingOptionsController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Pilih Pengiriman', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    controller.errorMessage.value,
                    style: TextStyles.dark16Regular,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (controller.shippingOptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_shipping, size: 64, color: AppColors.colorGrey),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'Tidak ada opsi pengiriman tersedia',
                    style: TextStyles.dark16Regular,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  itemCount: controller.shippingOptions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.m),
                  itemBuilder: (context, index) {
                    final option = controller.shippingOptions[index];
                    final isSelected = controller.selectedShipping.value?.id == option.id;

                    return InkWell(
                      onTap: () => controller.selectShipping(option),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.m),
                        decoration: BoxDecoration(
                          color: AppColors.colorWhite,
                          border: Border.all(
                            color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        option.courierName,
                                        style: TextStyles.dark16Semibold,
                                      ),
                                      const SizedBox(width: AppSpacing.s),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s,
                                          vertical: AppSpacing.xs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.colorPrimary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(AppRadius.small),
                                        ),
                                        child: Text(
                                          option.serviceName,
                                          style: TextStyles.primary12Regular,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.s),
                                  Text(
                                    option.description,
                                    style: TextStyles.grey12Regular,
                                  ),
                                  const SizedBox(height: AppSpacing.s),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        FormatterUtil.formatPrice(option.price),
                                        style: TextStyles.dark14Semibold,
                                      ),
                                      Text(
                                        'Estimasi: ${option.estimatedDelivery}',
                                        style: TextStyles.grey12Regular,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.m),
                            Radio<String>(
                              value: option.id,
                              groupValue: controller.selectedShipping.value?.id,
                              onChanged: (value) => controller.selectShipping(option),
                              activeColor: AppColors.colorPrimary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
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
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.selectedShipping.value != null
                          ? () => controller.confirmSelection()
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        foregroundColor: AppColors.colorWhite,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        disabledBackgroundColor: AppColors.colorLightGrey,
                      ),
                      child: Text('Pilih Pengiriman', style: TextStyles.white16Bold),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
