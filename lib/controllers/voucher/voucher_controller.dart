import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/checkout/checkout_repository.dart';
import '../../services/checkout/model/voucher_model.dart';

class VoucherController extends GetxController {
  final CheckoutRepository _checkoutRepository = locator<CheckoutRepository>();

  final RxList<VoucherModel> vouchers = <VoucherModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVouchers();
  }

  Future<void> loadVouchers() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _checkoutRepository.getAvailableVouchers();
      result.fold(
        (error) {
          errorMessage.value = error.message;
          isLoading.value = false;
        },
        (voucherList) {
          vouchers.assignAll(voucherList);
          isLoading.value = false;
        },
      );
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
      isLoading.value = false;
    }
  }

  void onVoucherSelected(VoucherModel voucher) {
    Get.back(result: voucher);
  }

  Future<VoucherModel?> validateVoucherCode(String code) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _checkoutRepository.validateVoucherCode(code);
      VoucherModel? validatedVoucher;
      
      result.fold(
        (error) {
          errorMessage.value = error.message;
          Get.snackbar(
            'Kode Voucher Tidak Valid',
            error.message,
            snackPosition: SnackPosition.BOTTOM,
          );
          isLoading.value = false;
        },
        (voucher) {
          validatedVoucher = voucher;
          isLoading.value = false;
          Get.back(result: voucher);
        },
      );
      
      return validatedVoucher;
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
      isLoading.value = false;
      return null;
    }
  }
}
