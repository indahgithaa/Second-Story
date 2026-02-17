import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/seller/store_info_controller.dart';
import '../../screens/seller/seller_address_selection_screen.dart';
import '../../screens/seller/seller_shipping_selection_screen.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class StoreInfoStep extends StatelessWidget {
  const StoreInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StoreInfoController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Existing store banner
          Obx(() => controller.hasExistingStore.value
              ? Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  margin: const EdgeInsets.only(bottom: AppSpacing.l),
                  decoration: BoxDecoration(
                    color: AppColors.colorPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: AppColors.colorPrimary),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.colorPrimary),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'Anda sudah memiliki toko. Anda dapat memperbarui informasi toko Anda di sini.',
                          style: TextStyles.dark12Regular,
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink()),

          // Store Name
          _buildLabel('Nama Toko', required: true),
          const SizedBox(height: 10),
          Obx(() => TextField(
            controller: TextEditingController(text: controller.storeName.value)
              ..selection = TextSelection.fromPosition(
                TextPosition(offset: controller.storeName.value.length),
              ),
            onChanged: controller.updateStoreName,
            decoration: _inputDecoration('Masukkan Nama Toko', '${controller.storeName.value.length}/30'),
            maxLength: 30,
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
          )),

          const SizedBox(height: 10),

          // Address
          _buildLabel('Alamat', required: true),
          const SizedBox(height: 10),
          Obx(() => InkWell(
            onTap: () => _showAddressSelection(controller),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.colorLightGrey),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: controller.selectedAddress.value != null
                        ? Text(
                            controller.selectedAddress.value!.fullAddress,
                            style: TextStyles.dark14Regular,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            'Mohon masukkan alamat toko',
                            style: TextStyles.lightGrey14Regular,
                          ),
                  ),
                  Text('Atur >', style: TextStyles.primary14Regular),
                ],
              ),
            ),
          )),

          const SizedBox(height: 10),

          // Shipping Services
          _buildLabel('Jasa Pengiriman', required: true),
          const SizedBox(height: 10),
          Obx(() => InkWell(
            onTap: () => _showShippingServicesSelection(controller),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.colorLightGrey),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: controller.selectedShippingServices.isNotEmpty
                        ? Text(
                            _formatShippingServices(controller.selectedShippingServices),
                            style: TextStyles.dark14Regular,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            'Pilih jasa pengiriman',
                            style: TextStyles.lightGrey14Regular,
                          ),
                  ),
                  Text('Lihat Semua >', style: TextStyles.primary14Regular),
                ],
              ),
            ),
          )),

          const SizedBox(height: AppSpacing.m),

          // Error Message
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

  void _showAddressSelection(StoreInfoController controller) {
    Get.to(() => const SellerAddressSelectionScreen())?.then((_) {
      // Reload addresses after returning
      controller.loadAddresses();
    });
  }

  void _showShippingServicesSelection(StoreInfoController controller) {
    Get.to(() => const SellerShippingSelectionScreen())?.then((_) {
      // No need to reload
    });
  }

  String _formatShippingServices(List<String> services) {
    if (services.isEmpty) return '';
    if (services.length == 1) return services.first;
    if (services.length == 2) return '${services[0]}, ${services[1]}';
    return '${services[0]}, ${services.length - 1}+ lainnya';
  }
}
