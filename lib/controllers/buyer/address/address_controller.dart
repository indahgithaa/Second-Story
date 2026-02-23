import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/checkout/checkout_repository.dart';
import 'package:second_story/services/buyer/checkout/model/shipping_address_model.dart';

class AddressController extends GetxController {
  final CheckoutRepository _checkoutRepository = locator<CheckoutRepository>();

  final RxList<ShippingAddressModel> addresses = <ShippingAddressModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _checkoutRepository.getUserAddresses();
      result.fold(
        (error) {
          errorMessage.value = error.message;
          isLoading.value = false;
        },
        (addressList) {
          addresses.assignAll(addressList);
          isLoading.value = false;
        },
      );
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
      isLoading.value = false;
    }
  }

  void onAddressSelected(ShippingAddressModel address) {
    Get.back(result: address);
  }

  void addAddress() {

  }

  void editAddress(ShippingAddressModel address) {

  }
}
