import 'package:get/get.dart';

class PaymentMethodController extends GetxController {
  final RxBool isTransferBankExpanded = false.obs;

  void toggleTransferBank() {
    isTransferBankExpanded.value = !isTransferBankExpanded.value;
  }
}
