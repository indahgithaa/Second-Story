import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/controllers/seller/profile/store_info_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerAddressSelectionScreen extends StatelessWidget {
  const SellerAddressSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StoreInfoController>();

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
          title: Text('Pilih Alamat', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoadingAddresses.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyles.dark16Regular,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        color: AppColors.colorBackground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.m,
                          vertical: AppSpacing.s,
                        ),
                        child: Text(
                          'Alamat Toko',
                          style: TextStyles.grey12Regular,
                        ),
                      ),
                      _buildAddressList(controller),
                    ],
                  ),
                ),
              ),
              _buildAddButton(controller),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAddressList(StoreInfoController controller) {
    return Obx(() {
      final addresses = controller.availableAddresses;
      final selectedAddress = controller.selectedAddress.value;

      if (addresses.isEmpty) {
        return Container(
          color: AppColors.colorWhite,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Center(
            child: Text(
              'Belum ada alamat tersimpan',
              style: TextStyles.grey14Regular,
            ),
          ),
        );
      }

      return Column(
        children: addresses.map((address) {
          final isSelected = selectedAddress?.id == address.id;

          return Container(
            color: AppColors.colorWhite,
            margin: const EdgeInsets.only(bottom: 1),
            child: InkWell(
              onTap: () {
                controller.selectAddress(address);
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border.all(color: AppColors.colorPrimary, width: 2)
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Radio<String>(
                      value: address.id,
                      groupValue: selectedAddress?.id,
                      onChanged: (value) {
                        controller.selectAddress(address);
                        Get.back();
                      },
                      activeColor: AppColors.colorPrimary,
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address.recipientName,
                                style: TextStyles.dark14Semibold,
                              ),
                              const SizedBox(width: AppSpacing.s),
                              if (address.isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.colorPrimary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(AppRadius.small),
                                  ),
                                  child: Text(
                                    'Utama',
                                    style: TextStyles.primary10Regular.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.phoneNumber,
                            style: TextStyles.grey12Regular,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.fullAddress,
                            style: TextStyles.dark12Regular,
                            maxLines: 3,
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
        }).toList(),
      );
    });
  }

  Widget _buildAddButton(StoreInfoController controller) {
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
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {

            Get.toNamed(AppRoutes.addressAdd);
          },
          icon: const Icon(Icons.add, color: AppColors.colorPrimary),
          label: Text(
            'Tambah Alamat Baru',
            style: TextStyles.primary14Semibold,
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            side: const BorderSide(color: AppColors.colorPrimary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        ),
      ),
    );
  }
}
