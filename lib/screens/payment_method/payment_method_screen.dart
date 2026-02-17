import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/payment_method/payment_method_controller.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../services/checkout/model/payment_method_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paymentController = Get.put(PaymentMethodController());
    final checkoutController = Get.find<CheckoutController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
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
          
          PaymentMethodModel? saldo;
          PaymentMethodModel? qris;
          PaymentMethodModel? cod;
          
          for (var method in allMethods) {
            final name = method.name.toLowerCase();
            if (name == 'saldo') saldo = method;
            else if (name == 'qris') qris = method;
            else if (name == 'cod') cod = method;
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (saldo != null)
                  _buildPaymentMethodCard(
                    controller: checkoutController,
                    method: saldo,
                    icon: _buildPaymentIcon('Saldo'),
                    isSelected: selectedMethod?.id == saldo.id,
                  ),
                if (saldo != null) const SizedBox(height: AppSpacing.m),
                
                if (qris != null)
                  _buildPaymentMethodCard(
                    controller: checkoutController,
                    method: qris,
                    icon: _buildPaymentIcon('QRIS'),
                    isSelected: selectedMethod?.id == qris.id,
                  ),
                if (qris != null) const SizedBox(height: AppSpacing.m),
                
                if (cod != null)
                  _buildPaymentMethodCard(
                    controller: checkoutController,
                    method: cod,
                    icon: _buildPaymentIcon('COD'),
                    isSelected: selectedMethod?.id == cod.id,
                  ),
                if (cod != null) const SizedBox(height: AppSpacing.m),
                
                _buildTransferBankSection(
                  paymentController,
                  checkoutController,
                  selectedMethod,
                ),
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
                color: Colors.white,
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

  Widget _buildTransferBankSection(
    PaymentMethodController paymentController,
    CheckoutController checkoutController,
    PaymentMethodModel? selectedMethod,
  ) {
    final isBankSelected = selectedMethod?.type.toLowerCase() == 'bank_transfer';
    
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: paymentController.toggleTransferBank,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isBankSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
                  width: isBankSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.colorPrimary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: AppColors.colorPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Text(
                      'Transfer Bank',
                      style: TextStyles.dark14Semibold,
                    ),
                  ),
                  Icon(
                    paymentController.isTransferBankExpanded.value
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.colorGrey,
                  ),
                ],
              ),
            ),
          ),
          if (paymentController.isTransferBankExpanded.value) ...[
            const SizedBox(height: AppSpacing.s),
            _buildBankOption(
              controller: checkoutController,
              bankName: 'BNI',
              bankCode: 'bni',
              icon: _buildPaymentIcon('BNI'),
              isSelected: selectedMethod?.name.toLowerCase() == 'bni',
            ),
            const SizedBox(height: AppSpacing.s),
            _buildBankOption(
              controller: checkoutController,
              bankName: 'BCA',
              bankCode: 'bca',
              icon: _buildPaymentIcon('BCA'),
              isSelected: selectedMethod?.name.toLowerCase() == 'bca',
            ),
          ],
        ],
      );
    });
  }

  Widget _buildBankOption({
    required CheckoutController controller,
    required String bankName,
    required String bankCode,
    required Widget icon,
    required bool isSelected,
  }) {
    final bankMethod = PaymentMethodModel(
      id: bankCode,
      name: bankName,
      type: 'bank_transfer',
      iconUrl: '',
    );
    
    return InkWell(
      onTap: () {
        controller.selectPaymentMethod(bankMethod);
        Get.back();
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        margin: const EdgeInsets.only(left: AppSpacing.l),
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: icon,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Text(
                bankName,
                style: TextStyles.dark14Semibold,
              ),
            ),
            Radio<String>(
              value: bankCode,
              groupValue: controller.selectedPaymentMethod.value?.id,
              onChanged: (value) {
                controller.selectPaymentMethod(bankMethod);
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
    if (methodName.toLowerCase() == 'saldo') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: Image.asset(
          'assets/images/wallet.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.colorPrimary.withOpacity(0.1),
              child: const Icon(
                Icons.account_balance_wallet,
                color: AppColors.colorPrimary,
                size: 24,
              ),
            );
          },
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
    } else if (methodName.toLowerCase() == 'cod') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.local_shipping,
          color: Colors.orange,
          size: 24,
        ),
      );
    } else if (methodName.toLowerCase() == 'bni') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.account_balance,
          color: Colors.orange,
          size: 24,
        ),
      );
    } else if (methodName.toLowerCase() == 'bca') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.account_balance,
          color: Colors.blue,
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
