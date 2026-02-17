import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../services/checkout/model/shipping_address_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class AddressSelectionScreen extends StatelessWidget {
  const AddressSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CheckoutController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Pilih Alamat', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Column(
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
                    _buildAddressList(controller),
                  ],
                ),
              ),
            ),
            _buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressList(CheckoutController controller) {
    return Obx(() {
      final addresses = _getMockAddresses();
      final selectedAddress = controller.shippingAddress.value;

      return Column(
        children: addresses.map((address) {
          return Container(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 1),
            child: InkWell(
              onTap: () {
                controller.selectShippingAddress(address);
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
                          controller.selectShippingAddress(address);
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
                      onTap: () {
                        // Navigate to edit address
                        _showEditDialog(address);
                      },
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

  Widget _buildAddButton() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            // Navigate to add address screen
            _showAddDialog();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            foregroundColor: Colors.white,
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

  void _showEditDialog(ShippingAddressModel address) {
    Get.snackbar(
      'Edit Alamat',
      'Fitur edit alamat akan segera hadir',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showAddDialog() {
    Get.snackbar(
      'Tambah Alamat',
      'Fitur tambah alamat akan segera hadir',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Mock data - replace with actual data
  List<ShippingAddressModel> _getMockAddresses() {
    return [
      ShippingAddressModel(
        id: '1',
        userId: 'user1',
        recipientName: 'Indah Githa',
        phoneNumber: '(+62) 878-6353-3982',
        address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6, Tulusrejo (Pagar Hitam)',
        city: 'KOTA MALANG',
        province: 'JAWA TIMUR',
        postalCode: '65141',
        isDefault: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ShippingAddressModel(
        id: '2',
        userId: 'user1',
        recipientName: 'Indah Githa',
        phoneNumber: '(+62) 878-6353-3982',
        address: 'Gedung F Filkom Universitas Brawijaya, Jalan Veteran No. 8, Ketawanggede',
        city: 'KOTA MALANG',
        province: 'JAWA TIMUR',
        postalCode: '65145',
        isDefault: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
