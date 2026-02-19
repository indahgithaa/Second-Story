import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import '../../components/badge/seller_badge.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CheckoutController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Checkout', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyles.dark16Regular,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAddressSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildProductSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildMessageSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildShippingSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildPaymentMethodSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildVoucherSection(controller),
                    const SizedBox(height: AppSpacing.s),
                    _buildPaymentSummarySection(controller),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              _buildBottomBar(controller),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAddressSection(CheckoutController controller) {
    return Obx(() {
      final address = controller.shippingAddress.value;

      return InkWell(
        onTap: () => Get.toNamed(AppRoutes.addressSelection),
        child: Container(
          color: AppColors.colorWhite,
          padding: const EdgeInsets.all(AppSpacing.m),
          child: address == null
              ? Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.colorPrimary),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        'Tambahkan alamat pengiriman',
                        style: TextStyles.dark14Regular,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: AppColors.colorPrimary, size: 20),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address.recipientName,
                                style: TextStyles.dark14Semibold,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '(${address.phoneNumber})',
                                style: TextStyles.coolGrey12Regular,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.fullAddress,
                            style: TextStyles.grey12Regular,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey),
                  ],
                ),
        ),
      );
    });
  }

  Widget _buildProductSection(CheckoutController controller) {
    return Obx(() {
      final item = controller.checkoutItem.value;
      if (item == null) return const SizedBox.shrink();

      final book = item.book;
      final seller = book.sellerInfo;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (seller != null) ...[
              Row(
                children: [
                  SellerBadge(verificationLevel: seller.sellerVerificationLevel),
                  const SizedBox(width: AppSpacing.s),
                  Text(
                    seller.fullname,
                    style: TextStyles.dark14Semibold,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  child: Image.network(
                    book.coverImageUrl ?? '',
                    width: 100,
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 110,
                        color: AppColors.colorLightGrey,
                        child: const Icon(Icons.book, color: AppColors.colorGrey),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: TextStyles.dark14Semibold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        FormatterUtil.formatPrice(book.price),
                        style: TextStyles.primary18Semibold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildMessageSection(CheckoutController controller) {
    return Obx(() {
      final message = controller.messageForSeller.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: InkWell(
          onTap: () {
            _showMessageDialog(controller);
          },
          child: Row(
            children: [
              Expanded(
                child: message.isEmpty
                    ? Text(
                        'Pesan untuk Penjual',
                        style: TextStyles.dark14Regular,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pesan untuk Penjual',
                            style: TextStyles.dark14Regular,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            message,
                            style: TextStyles.grey12Regular,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
              ),
              Text(
                message.isEmpty ? 'Tinggalkan Pesan' : '',
                style: TextStyles.grey12Regular,
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildShippingSection(CheckoutController controller) {
    return Obx(() {
      final shipping = controller.selectedShipping.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => controller.navigateToShippingOptions(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Opsi Pengiriman',
                    style: TextStyles.dark14Regular,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: TextStyles.grey12Regular,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
                    ],
                  ),
                ],
              ),
            ),
            if (shipping != null) ...[
              const SizedBox(height: AppSpacing.m),
              Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorBlueLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          shipping.courierName,
                          style: TextStyles.dark14Semibold,
                        ),
                        Text(
                          FormatterUtil.formatPrice(shipping.price),
                          style: TextStyles.dark14Semibold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      shipping.serviceName,
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildPaymentMethodSection(CheckoutController controller) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Metode Pembayaran',
            style: TextStyles.dark14Semibold,
          ),
          const SizedBox(height: AppSpacing.m),
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColors.colorOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(
                color: AppColors.colorOrange.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s),
                  decoration: BoxDecoration(
                    color: AppColors.colorOrange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: const Icon(
                    Icons.local_shipping,
                    color: AppColors.colorOrange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pembayaran Cash (COD)',
                        style: TextStyles.dark14Semibold,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Saat ini kami hanya menerima pembayaran tunai di tempat',
                        style: TextStyles.grey12Regular,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherSection(CheckoutController controller) {
    return Obx(() {
      final voucher = controller.appliedVoucher.value;

      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: InkWell(
          onTap: () {
            Get.toNamed(AppRoutes.voucher);
          },
          child: Row(
            children: [
              Text(
                'Voucher',
                style: TextStyles.dark14Regular,
              ),
              const SizedBox(width: AppSpacing.m),
              if (voucher != null) ...[
                Expanded(
                  child: Row(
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
                    ],
                  ),
                ),
              ] else
                const Spacer(),
              if (voucher == null)
                Text(
                  'Gunakan/Masukkan Kode',
                  style: TextStyles.grey12Regular,
                ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 16),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPaymentSummarySection(CheckoutController controller) {
    return Obx(() {
      return Container(
        color: AppColors.colorWhite,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rincian Pembayaran',
              style: TextStyles.dark14Semibold,
            ),
            const SizedBox(height: AppSpacing.m),
            _buildSummaryRow(
              'Subtotal Pesanan',
              FormatterUtil.formatPrice(controller.subtotalOrder.value),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSummaryRow(
              'Subtotal Pengiriman',
              FormatterUtil.formatPrice(controller.subtotalShipping.value),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSummaryRow(
              'Biaya Layanan',
              FormatterUtil.formatPrice(controller.serviceFee.value),
            ),
            if (controller.discount.value > 0) ...[
              const SizedBox(height: AppSpacing.s),
              _buildSummaryRow(
                'Diskon',
                '- ${FormatterUtil.formatPrice(controller.discount.value)}',
                valueColor: AppColors.colorGreen,
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyles.dark14Regular),
        Text(
          value,
          style: TextStyles.dark14Regular.copyWith(color: valueColor),
        ),
      ],
    );
  }

  Widget _buildBottomBar(CheckoutController controller) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total', style: TextStyles.grey14Regular),
                    Obx(() => Text(
                          FormatterUtil.formatPrice(controller.totalPayment.value),
                          style: TextStyles.primary20Semibold,
                        )),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Obx(() => ElevatedButton(
                    onPressed: controller.isCreatingOrder.value
                        ? null
                        : () => controller.createOrder(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      foregroundColor: AppColors.colorWhite,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.m,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: controller.isCreatingOrder.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.colorWhite),
                            ),
                          )
                        : Text('Buat Pesanan', style: TextStyles.white16Bold),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageDialog(CheckoutController controller) {
    final textController = TextEditingController(text: controller.messageForSeller.value);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.colorWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pesan untuk Penjual',
                style: TextStyles.dark18Semibold,
              ),
              const SizedBox(height: AppSpacing.m),
              TextField(
                controller: textController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan untuk penjual...',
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
                  contentPadding: const EdgeInsets.all(AppSpacing.m),
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.colorPrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      ),
                      child: Text('Batal', style: TextStyles.primary14Semibold),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.updateMessageForSeller(textController.text);
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      ),
                      child: Text('Simpan', style: TextStyles.white14Bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
