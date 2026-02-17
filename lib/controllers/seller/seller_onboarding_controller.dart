import 'package:get/get.dart';
import '../../screens/success/success_screen.dart';
import 'seller_verification_controller.dart';
import 'store_info_controller.dart';
import 'add_product_controller.dart';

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
      Get.snackbar('Error', 'User ID tidak ditemukan');
      return false;
    }

    switch (currentStep.value) {
      case 0:
        // Verify step 1 (Seller Verification)
        final success = await verificationController.submitVerification(userId!);
        if (success) {
          currentStep.value = 1;
          // Check for existing store when moving to step 2
          await storeInfoController.checkExistingStore(userId!);
          return true;
        }
        return false;

      case 1:
        // Verify step 2 (Store Info)
        final success = await storeInfoController.createStore(userId!);
        if (success) {
          // Save store ID and pass to product controller
          storeId = storeInfoController.createdStoreId;
          addProductController.storeId = storeId;
          currentStep.value = 2;
          return true;
        }
        return false;

      case 2:
        // Step 3 is handled by AddProductController directly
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
    
    // Show success screen first
    Get.off(() => SuccessScreen(
          title: 'Buku Berhasil Ditambahkan',
          description:
              'Buku pertamamu telah berhasil ditambahkan! Mulai kelola tokomu sekarang.',
          buttonText: 'Ke Toko Saya',
          onButtonPressed: () {
            // Pass store ID instead of user ID for direct store access
            if (storeId != null) {
              Get.offAllNamed('/seller/dashboard',
                  arguments: {'userId': userId, 'storeId': storeId});
            } else {
              Get.offAllNamed('/seller/dashboard', arguments: userId);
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
