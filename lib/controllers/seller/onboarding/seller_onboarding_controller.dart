import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/screens/shared/success/success_screen.dart';
import 'package:second_story/controllers/seller/verification/seller_verification_controller.dart';
import 'package:second_story/controllers/seller/profile/store_info_controller.dart';
import 'package:second_story/controllers/seller/products/add_product_controller.dart';

class SellerOnboardingController extends GetxController {
  RxInt currentStep = 0.obs;
  RxBool isCompleted = false.obs;

  final SellerVerificationController verificationController = Get.put(SellerVerificationController());
  final StoreInfoController storeInfoController = Get.put(StoreInfoController());
  final AddProductController addProductController = Get.put(AddProductController());

  String? userId;
  String? storeId;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is String) {
      userId = Get.arguments as String;
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step <= 2) {
      currentStep.value = step;
    }
  }

  Future<bool> nextStep() async {
    if (userId == null) {
      return false;
    }

    switch (currentStep.value) {
      case 0:

        final success = await verificationController.submitVerification(userId!);
        if (success) {
          currentStep.value = 1;

          // Pass verification data to store info controller
          storeInfoController.sellerPhoneNumber = verificationController.phoneNumber.value;
          storeInfoController.sellerEmail = verificationController.email.value;

          await storeInfoController.checkExistingStore(userId!);
          return true;
        }
        return false;

      case 1:

        final success = await storeInfoController.createStore(userId!);
        if (success) {

          storeId = storeInfoController.createdStoreId;
          addProductController.storeId = storeId;
          currentStep.value = 2;
          return true;
        }
        return false;

      case 2:

        return true;

      default:
        return false;
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  Future<void> completeOnboarding() async {
    isCompleted.value = true;


    Get.off(() => SuccessScreen(
          title: 'Buku Berhasil Ditambahkan',
          description:
              'Buku pertamamu telah berhasil ditambahkan! Mulai kelola tokomu sekarang.',
          buttonText: 'Ke Toko Saya',
          onButtonPressed: () {

            if (storeId != null) {
              Get.offAllNamed(AppRoutes.sellerDashboard,
                  arguments: {'userId': userId, 'storeId': storeId});
            } else {
              Get.offAllNamed(AppRoutes.sellerDashboard, arguments: userId);
            }
          },
        ));
  }

  void cancelOnboarding() {
    Get.back();
  }

  @override
  void onClose() {
    verificationController.dispose();
    storeInfoController.dispose();
    addProductController.dispose();
    super.onClose();
  }
}
