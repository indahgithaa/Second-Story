import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/address/address_controller.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class AddressSelectionScreen extends StatelessWidget {
  const AddressSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final addressController = Get.put(AddressController());
    final checkoutController = Get.find<CheckoutController>();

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
          if (addressController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (addressController.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(
                  addressController.errorMessage.value,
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
                          'Alamat',
                          style: TextStyles.grey12Regular,
                        ),
                      ),
                      _buildAddressList(addressController, checkoutController),
                    ],
                  ),
                ),
              ),
              _buildAddButton(addressController),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAddressList(
    AddressController addressController,
    CheckoutController checkoutController,
  ) {
    return Obx(() {
      final addresses = addressController.addresses;
      final selectedAddress = checkoutController.shippingAddress.value;

      return Column(
        children: addresses.map((address) {
          return Container(
            color: AppColors.colorWhite,
            margin: const EdgeInsets.only(bottom: 1),
            child: InkWell(
              onTap: () {
                checkoutController.selectShippingAddress(address);
                Get.back();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Radio<String>(
                        value: address.id,
                        groupValue: selectedAddress?.id,
                        onChanged: (value) {
                          checkoutController.selectShippingAddress(address);
                          Get.back();
                        },
                        activeColor: AppColors.colorPrimary,
                      ),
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
                              Text(
                                address.phoneNumber,
                                style: TextStyles.coolGrey12Regular,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.address,
                            style: TextStyles.dark12Regular,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${address.city.toUpperCase()}, ${address.province.toUpperCase()}, ID ${address.postalCode}',
                            style: TextStyles.dark12Regular,
                          ),
                          if (address.isDefault) ...[
                            const SizedBox(height: AppSpacing.s),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.colorPrimary,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Utama',
                                style: TextStyles.primary10Regular,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    InkWell(
                      onTap: () => addressController.editAddress(address),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Text(
                          'Ubah',
                          style: TextStyles.grey12Regular,
                        ),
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

  Widget _buildAddButton(AddressController controller) {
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
      child: SafeArea(
        child: ElevatedButton(
          onPressed: controller.addAddress,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            foregroundColor: AppColors.colorWhite,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            minimumSize: const Size(double.infinity, 48),
          ),
          child: Text('Tambah Alamat', style: TextStyles.white16Bold),
        ),
      ),
    );
  }
}
