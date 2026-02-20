import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../screens/success/success_screen.dart';
import '../../services/checkout/checkout_repository.dart';
import '../../services/checkout/model/shipping_address_model.dart';
import '../../services/checkout/model/shipping_option_model.dart';
import '../../services/checkout/model/payment_method_model.dart';
import '../../services/checkout/model/voucher_model.dart';
import '../../services/checkout/model/checkout_item_model.dart';
import '../../services/book/model/book_model.dart';
import '../../utils/payment_calculation_util.dart';
import '../../utils/order_util.dart';
import '../auth/auth_controller.dart';

class CheckoutController extends GetxController {
  final CheckoutRepository _checkoutRepository = locator<CheckoutRepository>();

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  final Rx<CheckoutItemModel?> checkoutItem = Rx<CheckoutItemModel?>(null);
  final Rx<ShippingAddressModel?> shippingAddress = Rx<ShippingAddressModel?>(null);
  final Rx<ShippingOptionModel?> selectedShipping = Rx<ShippingOptionModel?>(null);
  final Rx<PaymentMethodModel?> selectedPaymentMethod = Rx<PaymentMethodModel?>(null);
  final Rx<VoucherModel?> appliedVoucher = Rx<VoucherModel?>(null);

  final RxList<ShippingOptionModel> availableShippingOptions = <ShippingOptionModel>[].obs;
  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxList<VoucherModel> availableVouchers = <VoucherModel>[].obs;

  final RxString messageForSeller = ''.obs;

  final RxBool isCreatingOrder = false.obs;

  final RxDouble subtotalOrder = 0.0.obs;
  final RxDouble subtotalShipping = 0.0.obs;
  final RxDouble serviceFee = 0.0.obs;
  final RxDouble discount = 0.0.obs;
  final RxDouble totalPayment = 0.0.obs;

  @override
  void onInit() {
    super.onInit();

    final BookModel? book = Get.arguments as BookModel?;

    if (book != null) {
      checkoutItem.value = CheckoutItemModel(
        id: 'checkout_${DateTime.now().millisecondsSinceEpoch}',
        book: book,
        quantity: 1,
        price: book.price,
      );

      loadCheckoutData();
    } else {
      errorMessage.value = 'Data buku tidak ditemukan';
      isLoading.value = false;
    }
  }

  Future<void> loadCheckoutData() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final addressResult = await _checkoutRepository.getDefaultAddress();
      addressResult.fold(
        (error) => errorMessage.value = error.message,
        (address) => shippingAddress.value = address,
      );

      if (checkoutItem.value != null) {
        final shippingResult = await _checkoutRepository.getShippingOptions(
          checkoutItem.value!.book.sellerId,
        );
        shippingResult.fold(
          (error) {},
          (options) {
            availableShippingOptions.value = options;
            if (options.isNotEmpty) {
              selectedShipping.value = options.first;
            }
          },
        );
      }

      final paymentResult = await _checkoutRepository.getPaymentMethods();
      paymentResult.fold(
        (error) {},
        (methods) {
          paymentMethods.value = methods;

          final hasQris = methods.any((m) => m.name.toLowerCase() == 'qris');
          if (!hasQris) {
            paymentMethods.add(PaymentMethodModel(
              id: 'qris',
              name: 'QRIS',
              type: 'qris',
              iconUrl: '',
              isActive: true,
            ));
          }

          final hasCod = methods.any((m) => m.name.toLowerCase() == 'cod');
          if (!hasCod) {
            paymentMethods.add(PaymentMethodModel(
              id: 'cod',
              name: 'COD',
              type: 'cod',
              iconUrl: '',
              isActive: true,
            ));
          }

          if (paymentMethods.isNotEmpty) {
            selectedPaymentMethod.value = paymentMethods.first;
          }
        },
      );

      final voucherResult = await _checkoutRepository.getAvailableVouchers();
      voucherResult.fold(
        (error) {},
        (vouchers) => availableVouchers.value = vouchers,
      );

      calculatePayment();
    } finally {
      isLoading.value = false;
    }
  }

  void calculatePayment() {
    if (checkoutItem.value == null) return;

    final item = checkoutItem.value!;
    subtotalOrder.value = item.subtotal;
    subtotalShipping.value = selectedShipping.value?.price ?? 0.0;
    serviceFee.value = PaymentCalculationUtil.calculateServiceFee(subtotalOrder.value);

    if (appliedVoucher.value != null) {
      final voucher = appliedVoucher.value!;
      if (voucher.discountType == 'shipping') {
        final originalShipping = subtotalShipping.value;
        subtotalShipping.value = PaymentCalculationUtil.calculateShippingCost(
          originalShipping,
          voucher: voucher,
          subtotal: subtotalOrder.value,
        );
        discount.value = originalShipping - subtotalShipping.value;
      } else {
        discount.value = PaymentCalculationUtil.calculateDiscount(
          subtotalOrder.value,
          voucher,
        );
      }
    } else {
      discount.value = 0.0;
    }

    totalPayment.value = PaymentCalculationUtil.calculateTotal(
      subtotal: subtotalOrder.value,
      shippingCost: subtotalShipping.value,
      serviceFee: serviceFee.value,
      discount: appliedVoucher.value?.discountType != 'shipping' ? discount.value : 0,
    );
  }

  void selectShippingOption(ShippingOptionModel option) {
    selectedShipping.value = option;
    calculatePayment();
  }

  void selectPaymentMethod(PaymentMethodModel method) {
    selectedPaymentMethod.value = method;
  }

  void selectShippingAddress(ShippingAddressModel address) {
    shippingAddress.value = address;
  }

  void navigateToAddressSelection() {
    Get.toNamed(AppRoutes.addressSelection);
  }

  void updateMessageForSeller(String message) {
    messageForSeller.value = message;
  }

  Future<void> applyVoucherCode(String code) async {
    if (code.trim().isEmpty) {
      return;
    }

    final result = await _checkoutRepository.validateVoucherCode(code);

    result.fold(
      (error) {

      },
      (voucher) {
        if (subtotalOrder.value < voucher.minPurchase) {
          return;
        }

        appliedVoucher.value = voucher;
        calculatePayment();
        Get.back();
      },
    );
  }

  void applyVoucher(VoucherModel voucher) {
    if (subtotalOrder.value < voucher.minPurchase) {
      return;
    }

    appliedVoucher.value = voucher;
    calculatePayment();
    Get.back();
  }

  void removeVoucher() {
    appliedVoucher.value = null;
    calculatePayment();
  }

  Future<void> createOrder() async {
    print('=== Creating Order ===');
    if (checkoutItem.value == null) {
      Get.snackbar(
        'Error',
        'Data pesanan tidak ditemukan',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (shippingAddress.value == null) {
      Get.snackbar(
        'Alamat Pengiriman Belum Dipilih',
        'Silakan pilih alamat pengiriman terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (selectedShipping.value == null) {
      Get.snackbar(
        'Metode Pengiriman Belum Dipilih',
        'Silakan pilih metode pengiriman terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (selectedPaymentMethod.value == null) {
      Get.snackbar(
        'Metode Pembayaran Belum Dipilih',
        'Silakan pilih metode pembayaran terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isCreatingOrder.value = true;

    try {
      print('Generating order number...');
      final orderNumber = OrderUtil.generateDetailedOrderNumber();
      print('Order number generated: $orderNumber');

      print('Preparing order data...');
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.uid ?? '';
      final bookData = checkoutItem.value!.book;
      
      final orderData = {
        'order_number': orderNumber,
        'user_id': userId,
        'seller_id': bookData.sellerId,
        'seller_name': bookData.sellerInfo?.fullname ?? '',
        'seller_avatar': '',
        'item': checkoutItem.value!.toJson(),
        'shipping_address': shippingAddress.value!.toJson(),
        'shipping_method': selectedShipping.value != null 
            ? '${selectedShipping.value!.courierName} - ${selectedShipping.value!.serviceName}'
            : null,
        'shipping_cost': subtotalShipping.value,
        'payment_method': selectedPaymentMethod.value?.name,
        'subtotal': subtotalOrder.value,
        'service_fee': serviceFee.value,
        'discount': discount.value,
        'total': totalPayment.value,
        'message_for_seller': messageForSeller.value,
        'voucher_id': appliedVoucher.value?.id,
        'voucher_code': appliedVoucher.value?.code,
        'status': 'ordered',
      };
      print('Order data prepared');

      print('Calling repository createOrder...');
      final result = await _checkoutRepository.createOrder(
        addressId: shippingAddress.value!.id,
        shippingOptionId: selectedShipping.value!.id,
        paymentMethodId: selectedPaymentMethod.value!.id,
        orderData: orderData,
      );
      print('Repository call completed');

      isCreatingOrder.value = false;

      result.fold(
        (error) {
          print('Error creating order: ${error.message}');
          Get.snackbar(
            'Gagal Membuat Pesanan',
            error.message,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 3),
          );
        },
        (orderId) {
          print('Order created successfully: $orderId with order number: $orderNumber');
          Get.off(() => SuccessScreen(
                title: 'Pesanan Berhasil',
                description:
                    'Pesanan bukumu telah berhasil dibuat dengan nomor pesanan $orderNumber. Sambil menunggu konfirmasi seller, yuk cari buku favorit lainnya!',
                buttonText: 'Kembali ke Beranda',
                onButtonPressed: () {
                  Get.offAllNamed(AppRoutes.main);
                },
              ));
        },
      );
    } catch (e, stackTrace) {
      print('Exception in createOrder: $e');
      print('Stack trace: $stackTrace');
      isCreatingOrder.value = false;
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: $e',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void navigateToShippingOptions() {
    if (checkoutItem.value == null) return;

    Get.toNamed(
      '/shipping-options',
      arguments: {
        'sellerId': checkoutItem.value!.book.sellerId,
        'currentShipping': selectedShipping.value,
      },
    )?.then((selectedOption) {
      if (selectedOption != null && selectedOption is ShippingOptionModel) {
        selectShippingOption(selectedOption);
      }
    });
  }

  void navigateToPaymentMethods() {

  }
}
