import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../services/checkout/model/voucher_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class VoucherBottomSheet extends StatelessWidget {
  final CheckoutController controller;

  const VoucherBottomSheet({
    super.key,
    required this.controller,
  });

  static void show(BuildContext context, CheckoutController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoucherBottomSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final voucherCodeController = TextEditingController();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.colorLightGrey, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Gunakan Voucher',
                    style: TextStyles.dark18Semibold,
                  ),
                ),
                InkWell(
                  onTap: () => Get.back(),
                  child: const Icon(Icons.close, color: AppColors.colorGrey),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: SingleChildScrollView(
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
                          .map((voucher) => _buildVoucherCard(voucher))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(VoucherModel voucher) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.colorLightGrey),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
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
          Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.colorLightGrey),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: voucher.isValid
                    ? () => controller.applyVoucher(voucher)
                    : null,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.medium),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                  child: Center(
                    child: Text(
                      voucher.isValid ? 'Gunakan' : 'Tidak Tersedia',
                      style: voucher.isValid
                          ? TextStyles.primary14Semibold
                          : TextStyles.grey14Regular,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
