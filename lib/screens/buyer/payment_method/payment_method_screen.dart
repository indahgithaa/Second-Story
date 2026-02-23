import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/services/buyer/checkout/model/payment_method_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final checkoutController = Get.find<CheckoutController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Metode Pembayaran', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          final selectedMethod = checkoutController.selectedPaymentMethod.value;
          final allMethods = checkoutController.paymentMethods;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...allMethods.map((method) {
                  return Column(
                    children: [
                      _buildPaymentMethodCard(
                        controller: checkoutController,
                        method: method,
                        icon: _buildPaymentIcon(method.name),
                        isSelected: selectedMethod?.id == method.id,
                      ),
                      const SizedBox(height: AppSpacing.m),
                    ],
                  );
                }).toList(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPaymentMethodCard({
    required CheckoutController controller,
    required PaymentMethodModel method,
    required Widget icon,
    required bool isSelected,
  }) {
    if (method.id.isEmpty) return const SizedBox.shrink();

    return InkWell(
      onTap: () {
        controller.selectPaymentMethod(method);
        Get.back();
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.colorWhite,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: icon,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.name,
                    style: TextStyles.dark14Semibold,
                  ),
                  if (method.balance != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '(${FormatterUtil.formatPrice(method.balance!)})',
                      style: TextStyles.coolGrey12Regular,
                    ),
                  ],
                ],
              ),
            ),
            Radio<String>(
              value: method.id,
              groupValue: controller.selectedPaymentMethod.value?.id,
              onChanged: (value) {
                controller.selectPaymentMethod(method);
                Get.back();
              },
              activeColor: AppColors.colorPrimary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentIcon(String methodName) {
    if (methodName.toLowerCase().contains('cod')) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.colorOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.local_shipping,
          color: AppColors.colorOrange,
          size: 24,
        ),
      );
    } else if (methodName.toLowerCase() == 'qris') {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.colorPrimary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.qr_code,
          color: AppColors.colorPrimary,
          size: 24,
        ),
      );
    } else if (methodName.toLowerCase() == 'bni') {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.colorOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.account_balance,
          color: AppColors.colorOrange,
          size: 24,
        ),
      );
    } else if (methodName.toLowerCase() == 'bca') {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.colorBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.account_balance,
          color: AppColors.colorBlue,
          size: 24,
        ),
      );
    } else {
      return Container(
        color: AppColors.colorPrimary.withOpacity(0.1),
        child: const Icon(
          Icons.account_balance_wallet,
          color: AppColors.colorPrimary,
          size: 20,
        ),
      );
    }
  }
}
