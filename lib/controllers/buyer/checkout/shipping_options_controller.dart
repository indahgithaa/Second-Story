import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/checkout/checkout_repository.dart';
import 'package:second_story/services/buyer/checkout/model/shipping_option_model.dart';

class ShippingOptionsController extends GetxController {
  final CheckoutRepository _checkoutRepository = locator<CheckoutRepository>();

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<ShippingOptionModel> shippingOptions = <ShippingOptionModel>[].obs;
  final Rx<ShippingOptionModel?> selectedShipping = Rx<ShippingOptionModel?>(null);

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      final sellerId = args['sellerId'] as String?;
      final currentShipping = args['currentShipping'] as ShippingOptionModel?;

      selectedShipping.value = currentShipping;

      if (sellerId != null) {
        loadShippingOptions(sellerId);
      }
    }
  }

  Future<void> loadShippingOptions(String sellerId) async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _checkoutRepository.getShippingOptions(sellerId);

    result.fold(
      (error) {
        errorMessage.value = error.message;
        isLoading.value = false;
      },
      (options) {
        shippingOptions.value = options;
        isLoading.value = false;
      },
    );
  }

  void selectShipping(ShippingOptionModel option) {
    selectedShipping.value = option;
  }

  void confirmSelection() {
    if (selectedShipping.value != null) {
      Get.back(result: selectedShipping.value);
    }
  }
}
