import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/badge/seller_badge.dart';
import '../../controllers/checkout/checkout_controller.dart';
import '../../services/checkout/model/payment_method_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';
import '../voucher/voucher_screen.dart';
import '../payment_method/payment_method_screen.dart';
import '../address/address_selection_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CheckoutController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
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
        onTap: () => Get.to(() => const AddressSelectionScreen()),
        child: Container(
          color: Colors.white,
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
        color: Colors.white,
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
        color: Colors.white,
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
        color: Colors.white,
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
                  color: const Color(0xFFC1E8FF).withOpacity(0.2),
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
    return Obx(() {
      final paymentMethod = controller.selectedPaymentMethod.value;
      
      // Determine which methods to show - always show 3 methods
      List<dynamic> displayedMethods = [];
      
      // Get all available methods
      final allMethods = controller.paymentMethods;
      
      // Find Saldo, QRIS, COD
      PaymentMethodModel? saldo;
      PaymentMethodModel? qris;
      PaymentMethodModel? cod;
      
      for (var method in allMethods) {
        final name = method.name.toLowerCase();
        if (name == 'saldo') saldo = method;
        else if (name == 'qris') qris = method;
        else if (name == 'cod') cod = method;
      }
      
      // If bank transfer is selected, show it first, then QRIS and COD
      if (paymentMethod?.type.toLowerCase() == 'bank_transfer') {
        displayedMethods.add(paymentMethod);
        if (qris != null) displayedMethods.add(qris);
        if (cod != null) displayedMethods.add(cod);
      } else {
        // Show Saldo, QRIS, and COD by default
        if (saldo != null) displayedMethods.add(saldo);
        if (qris != null) displayedMethods.add(qris);
        if (cod != null) displayedMethods.add(cod);
      }

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Metode Pembayaran',
                  style: TextStyles.dark14Semibold,
                ),
                InkWell(
                  onTap: () => Get.to(() => const PaymentMethodScreen()),
                  child: Row(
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
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            ...displayedMethods.map((method) {
              final isSelected = paymentMethod?.id == method.id;
              final isBankTransfer = method.type?.toLowerCase() == 'bank_transfer';
              
              return InkWell(
                onTap: () => controller.selectPaymentMethod(method),
                child: Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.s),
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
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isBankTransfer ? AppColors.colorPrimary.withOpacity(0.1) : Colors.white,
                          borderRadius: isBankTransfer ? null : BorderRadius.circular(AppRadius.small),
                          shape: isBankTransfer ? BoxShape.circle : BoxShape.rectangle,
                        ),
                        child: isBankTransfer
                            ? const Icon(
                                Icons.account_balance,
                                color: AppColors.colorPrimary,
                                size: 18,
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.small),
                                child: _buildPaymentIcon(method.name),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isBankTransfer ? 'Transfer Bank' : method.name,
                              style: TextStyles.dark14Semibold,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (isBankTransfer) ...[
                              Text(
                                method.name,
                                style: TextStyles.grey12Regular,
                              ),
                            ] else if (method.balance != null) ...[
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
                        groupValue: paymentMethod?.id,
                        onChanged: (value) => controller.selectPaymentMethod(method),
                        activeColor: AppColors.colorPrimary,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _buildPaymentIcon(String methodName) {
    if (methodName.toLowerCase() == 'saldo') {
      return Image.asset(
        'assets/images/wallet.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.colorPrimary.withOpacity(0.1),
            child: const Icon(
              Icons.account_balance_wallet,
              color: AppColors.colorPrimary,
              size: 20,
            ),
          );
        },
      );
    } else if (methodName.toLowerCase() == 'qris') {
      return Container(
        color: AppColors.colorPrimary.withOpacity(0.1),
        padding: const EdgeInsets.all(4),
        child: const Icon(
          Icons.qr_code,
          color: AppColors.colorPrimary,
          size: 20,
        ),
      );
    } else if (methodName.toLowerCase() == 'cod') {
      return Container(
        color: Colors.orange.withOpacity(0.1),
        padding: const EdgeInsets.all(4),
        child: const Icon(
          Icons.local_shipping,
          color: Colors.orange,
          size: 20,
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

  Widget _buildVoucherSection(CheckoutController controller) {
    return Obx(() {
      final voucher = controller.appliedVoucher.value;

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.all(AppSpacing.m),
        child: InkWell(
          onTap: () {
            Get.to(() => const VoucherScreen());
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
        color: Colors.white,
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
                valueColor: Colors.green,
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
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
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
                      foregroundColor: Colors.white,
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
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
        backgroundColor: Colors.white,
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
