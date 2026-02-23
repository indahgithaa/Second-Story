import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/profile/store_info_controller.dart';
import 'package:second_story/controllers/seller/shipping/shipping_settings_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerShippingSelectionScreen extends StatelessWidget {
  const SellerShippingSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storeController = Get.find<StoreInfoController>();
    final shippingController = Get.put(ShippingSettingsController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Pilih Jasa Pengiriman', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (shippingController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Container(
                        padding: const EdgeInsets.all(AppSpacing.m),
                        decoration: BoxDecoration(
                          color: AppColors.colorOrangeShade50,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          border: Border.all(color: AppColors.colorOrangeShade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: AppColors.colorOrangeShade700),
                            const SizedBox(width: AppSpacing.s),
                            Expanded(
                              child: Text(
                                'Pilih jasa pengiriman yang ingin kamu aktifkan untuk toko.',
                                style: TextStyles.dark12Regular.copyWith(
                                  color: AppColors.colorOrangeShade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.l),


                      Text('Reguler (Cashless)', style: TextStyles.dark14Semibold),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Layanan pengiriman dengan durasi pengiriman 2-7 hari tergantung lokasi tujuan',
                        style: TextStyles.grey12Regular,
                      ),
                      const SizedBox(height: AppSpacing.m),


                      ...shippingController.regularServices.map((service) =>
                        _buildServiceItem(storeController, service)),


                      if (shippingController.cargoServices.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.l),
                        Text('Hemat Kargo', style: TextStyles.dark14Semibold),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Layanan pengiriman ekonomis dengan durasi pengiriman 2-14 hari tergantung lokasi tujuan',
                          style: TextStyles.grey12Regular,
                        ),
                        const SizedBox(height: AppSpacing.m),
                        ...shippingController.cargoServices.map((service) =>
                          _buildServiceItem(storeController, service)),
                      ],
                    ],
                  ),
                ),
              ),
              _buildBottomButton(storeController),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildServiceItem(StoreInfoController controller, service) {
    return Obx(() {
      final isSelected = controller.selectedShippingServices.contains(service.name);

      return Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        child: InkWell(
          onTap: () {
            controller.toggleShippingService(service.name);
          },
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColors.colorWhite,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(
                color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.colorPrimary : AppColors.colorTransparent,
                    border: Border.all(
                      color: isSelected ? AppColors.colorPrimary : AppColors.colorGrey,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: AppColors.colorWhite,
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.m),


                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              service.name,
                              style: TextStyles.dark14Semibold,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: AppColors.colorGrey,
                          ),
                          if (service.isCOD) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.colorRedShade50,
                                borderRadius: BorderRadius.circular(AppRadius.small),
                              ),
                              child: Text(
                                'COD',
                                style: TextStyles.dark10Regular.copyWith(
                                  color: AppColors.colorRed,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        service.description,
                        style: TextStyles.grey12Regular,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBottomButton(StoreInfoController controller) {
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
      child: Obx(() {
        final hasSelection = controller.selectedShippingServices.isNotEmpty;

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: hasSelection
                ? () => Get.back()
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
            child: Text(
              'Pilih (${controller.selectedShippingServices.length})',
              style: TextStyles.white14SemiBold,
            ),
          ),
        );
      }),
    );
  }
}
