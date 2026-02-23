import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/voucher/voucher_controller.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/services/buyer/checkout/model/voucher_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class VoucherScreen extends StatelessWidget {
  const VoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final voucherController = Get.put(VoucherController());
    final checkoutController = Get.find<CheckoutController>();
    final voucherCodeController = TextEditingController();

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
          title: Text('Voucher', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (voucherController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (voucherController.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(
                  voucherController.errorMessage.value,
                  style: TextStyles.dark16Regular,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                        if (voucherCodeController.text.isNotEmpty) {
                          voucherController.validateVoucherCode(voucherCodeController.text).then((voucher) {
                            if (voucher != null) {
                              checkoutController.applyVoucher(voucher);
                            }
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        foregroundColor: AppColors.colorWhite,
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

                if (voucherController.vouchers.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Text(
                        'Tidak ada voucher tersedia',
                        style: TextStyles.grey14Regular,
                      ),
                    ),
                  )
                else
                  Column(
                    children: voucherController.vouchers
                        .map((voucher) => _buildVoucherCard(
                              voucher,
                              checkoutController,
                            ))
                        .toList(),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildVoucherCard(
    VoucherModel voucher,
    CheckoutController checkoutController,
  ) {
    return Obx(() {
      final selectedVoucher = checkoutController.appliedVoucher.value;
      final isSelected = selectedVoucher?.code == voucher.code;

      return InkWell(
        onTap: voucher.isValid
            ? () {
                checkoutController.applyVoucher(voucher);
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
                        checkoutController.applyVoucher(voucher);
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
