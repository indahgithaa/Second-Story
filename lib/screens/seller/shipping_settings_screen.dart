import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/seller/shipping_settings_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class ShippingSettingsScreen extends StatelessWidget {
  const ShippingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShippingSettingsController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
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
                // Info Banner
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange.shade700),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'Cek pengaturan jasa kirim tokomu di halaman ini.',
                          style: TextStyles.dark12Regular.copyWith(
                            color: Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.l),

                // Regular Services Header
                Text('Reguler (Cashless)', style: TextStyles.dark14Semibold),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Layanan pengiriman dengan durasi pengiriman 2-7 hari tergantung lokasi tujuan',
                  style: TextStyles.grey12Regular,
                ),
                const SizedBox(height: AppSpacing.m),
                
                // Regular Services List
                ...controller.regularServices.map((service) => _buildServiceItem(controller, service)),

                // Cargo Services Section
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
            // Icon with info indicator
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
            
            // Service info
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
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(AppRadius.small),
                          ),
                          child: Text(
                            'COD',
                            style: TextStyles.dark10Regular.copyWith(
                              color: Colors.red,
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
            
            // Toggle switch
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
