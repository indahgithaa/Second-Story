import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/shipping/shipping_settings_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ShippingSettingsScreen extends StatelessWidget {
  const ShippingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShippingSettingsController());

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
          title: Text('Jasa Kirim', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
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
                          'Cek pengaturan jasa kirim tokomu di halaman ini.',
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


                ...controller.regularServices.map((service) => _buildServiceItem(controller, service)),


                if (controller.cargoServices.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.l),
                  Text('Hemat Kargo', style: TextStyles.dark14Semibold),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Layanan pengiriman ekonomis dengan durasi pengiriman 2-14 hari tergantung lokasi tujuan',
                    style: TextStyles.grey12Regular,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  ...controller.cargoServices.map((service) => _buildServiceItem(controller, service)),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildServiceItem(ShippingSettingsController controller, service) {
    return Obx(() {
      final isEnabled = controller.isServiceEnabled(service.id);

      return Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(
            color: isEnabled ? AppColors.colorPrimary : AppColors.colorLightGrey,
            width: isEnabled ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.colorPrimary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                color: AppColors.colorPrimary,
                size: 20,
              ),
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

            const SizedBox(width: AppSpacing.s),


            Switch(
              value: isEnabled,
              onChanged: controller.isSaving.value
                  ? null
                  : (value) => controller.toggleService(service.id, value),
              activeColor: AppColors.colorPrimary,
            ),
          ],
        ),
      );
    });
  }
}
