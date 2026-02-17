import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../services/checkout/model/voucher_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class VoucherScreen extends StatelessWidget {
  const VoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CheckoutController>();
    final voucherCodeController = TextEditingController();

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
          title: Text('Voucher', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Voucher code input
              Text(
                'Masukkan Kode Voucher',
                style: TextStyles.dark14Semibold,
              ),
              const SizedBox(height: AppSpacing.s),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: voucherCodeController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan kode voucher',
                        hintStyle: TextStyles.grey14Regular,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          borderSide: const BorderSide(color: AppColors.colorLightGrey),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          borderSide: const BorderSide(color: AppColors.colorLightGrey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          borderSide: const BorderSide(color: AppColors.colorPrimary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.m,
                          vertical: AppSpacing.s,
                        ),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      style: TextStyles.dark14Regular,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  ElevatedButton(
                    onPressed: () {
                      controller.applyVoucherCode(voucherCodeController.text);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.l,
                        vertical: AppSpacing.m,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Pakai', style: TextStyles.white14Bold),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                'Voucher Tersedia',
                style: TextStyles.dark14Semibold,
              ),
              const SizedBox(height: AppSpacing.m),

              Obx(() {
                if (controller.availableVouchers.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Text(
                        'Tidak ada voucher tersedia',
                        style: TextStyles.grey14Regular,
                      ),
                    ),
                  );
                }

                return Column(
                  children: controller.availableVouchers
                      .map((voucher) => _buildVoucherCard(voucher, controller))
                      .toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoucherCard(VoucherModel voucher, CheckoutController controller) {
    return Obx(() {
      final selectedVoucher = controller.appliedVoucher.value;
      final isSelected = selectedVoucher?.code == voucher.code;
      
      return InkWell(
        onTap: voucher.isValid
            ? () {
                controller.applyVoucher(voucher);
                Get.back();
              }
            : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.m),
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.colorPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppRadius.small),
                          ),
                          child: Text(
                            voucher.code,
                            style: TextStyles.primary12Semibold,
                          ),
                        ),
                        const Spacer(),
                        if (!voucher.isValid)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.colorGrey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppRadius.small),
                            ),
                            child: Text(
                              'Tidak tersedia',
                              style: TextStyles.grey10Regular,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      voucher.title,
                      style: TextStyles.dark14Semibold,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      voucher.description,
                      style: TextStyles.grey12Regular,
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      'Min. pembelian ${FormatterUtil.formatPrice(voucher.minPurchase)}',
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Radio<String>(
                value: voucher.code,
                groupValue: selectedVoucher?.code,
                onChanged: voucher.isValid
                    ? (value) {
                        controller.applyVoucher(voucher);
                        Get.back();
                      }
                    : null,
                activeColor: AppColors.colorPrimary,
              ),
            ],
          ),
        ),
      );
    });
  }
}
