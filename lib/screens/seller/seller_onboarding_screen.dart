import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/seller/seller_onboarding_controller.dart';
import '../../controllers/seller/add_product_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import 'seller_verification_step.dart';
import 'store_info_step.dart';
import 'upload_product_step.dart';

class SellerOnboardingScreen extends StatelessWidget {
  const SellerOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerOnboardingController());

    return Scaffold(
      backgroundColor: AppColors.colorWhite,
      appBar: AppBar(
        backgroundColor: AppColors.colorWhite,
        surfaceTintColor: AppColors.colorWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
          onPressed: () => controller.cancelOnboarding(),
        ),
        actions: [
          TextButton(
            onPressed: () => controller.cancelOnboarding(),
            child: Text(
              'Simpan',
              style: TextStyles.primary14Regular,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Steps Indicator
          Obx(() => _buildStepIndicator(controller.currentStep.value)),
          
          // Content
          Expanded(
            child: Obx(() {
              switch (controller.currentStep.value) {
                case 0:
                  return const SellerVerificationStep();
                case 1:
                  return const StoreInfoStep();
                case 2:
                  return const UploadProductStep();
                default:
                  return const SellerVerificationStep();
              }
            }),
          ),

          // Bottom Navigation
          Obx(() => _buildBottomNavigation(controller)),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(int currentStep) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.m,
      ),
      child: Row(
        children: [
          _buildStep(0, currentStep, 'Verifikasi Data Diri'),
          _buildStepLine(currentStep >= 1),
          _buildStep(1, currentStep, 'Informasi Toko'),
          _buildStepLine(currentStep >= 2),
          _buildStep(2, currentStep, 'Upload Produk'),
        ],
      ),
    );
  }

  Widget _buildStep(int step, int currentStep, String label) {
    final isCompleted = currentStep > step;
    final isCurrent = currentStep == step;
    
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted || isCurrent
                  ? AppColors.colorPrimary
                  : AppColors.colorWhite,
              shape: BoxShape.circle,
              border: Border.all(
                color: isCompleted || isCurrent
                    ? AppColors.colorPrimary
                    : AppColors.colorLightGrey,
                width: 2,
              ),
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.colorWhite,
                    )
                  : Text(
                      '${step + 1}',
                      style: TextStyles.dark12SemiBold.copyWith(
                        color: isCurrent
                            ? AppColors.colorWhite
                            : AppColors.colorGrey,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyles.dark10Regular.copyWith(
              color: isCurrent ? AppColors.colorPrimary : AppColors.colorGrey,
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(bool isCompleted) {
    return Container(
      width: 30,
      height: 2,
      margin: const EdgeInsets.only(bottom: 32),
      color: isCompleted ? AppColors.colorPrimary : AppColors.colorLightGrey,
    );
  }

  Widget _buildBottomNavigation(SellerOnboardingController controller) {
    final isLoading = _isCurrentStepLoading(controller);
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (controller.currentStep.value > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : () => controller.previousStep(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                  side: const BorderSide(color: AppColors.colorPrimary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
                child: Text(
                  'Kembali',
                  style: TextStyles.primary14SemiBold,
                ),
              ),
            ),
          if (controller.currentStep.value > 0) const SizedBox(width: AppSpacing.m),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _handleNextButton(controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.colorPrimary,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.colorWhite),
                      ),
                    )
                  : Text(
                      controller.currentStep.value == 2 ? 'Kirim' : 'Lanjut',
                      style: TextStyles.white14SemiBold,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isCurrentStepLoading(SellerOnboardingController controller) {
    switch (controller.currentStep.value) {
      case 0:
        return controller.verificationController.isLoading.value;
      case 1:
        return controller.storeInfoController.isLoading.value;
      case 2:
        final addProductController = Get.find<AddProductController>();
        return addProductController.isLoading.value ||
               addProductController.isUploadingImages.value;
      default:
        return false;
    }
  }

  Future<void> _handleNextButton(SellerOnboardingController controller) async {
    if (controller.currentStep.value == 2) {
      // On last step, submit product and complete onboarding
      final addProductController = Get.find<AddProductController>();
      final success = await addProductController.submitProduct();
      
      if (success) {
        await controller.completeOnboarding();
      }
    } else {
      // Move to next step
      await controller.nextStep();
    }
  }
}
