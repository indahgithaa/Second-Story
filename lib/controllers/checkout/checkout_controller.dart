import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/checkout/checkout_repository.dart';
import '../../services/checkout/model/shipping_address_model.dart';
import '../../services/checkout/model/shipping_option_model.dart';
import '../../services/checkout/model/payment_method_model.dart';
import '../../services/checkout/model/voucher_model.dart';
import '../../services/checkout/model/checkout_item_model.dart';
import '../../services/book/model/book_model.dart';
import '../../utils/payment_calculation_util.dart';

class CheckoutController extends GetxController {
  final CheckoutRepository _checkoutRepository = locator<CheckoutRepository>();

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  // Checkout data
  final Rx<CheckoutItemModel?> checkoutItem = Rx<CheckoutItemModel?>(null);
  final Rx<ShippingAddressModel?> shippingAddress = Rx<ShippingAddressModel?>(null);
  final Rx<ShippingOptionModel?> selectedShipping = Rx<ShippingOptionModel?>(null);
  final Rx<PaymentMethodModel?> selectedPaymentMethod = Rx<PaymentMethodModel?>(null);
  final Rx<VoucherModel?> appliedVoucher = Rx<VoucherModel?>(null);

  // Lists
  final RxList<ShippingOptionModel> availableShippingOptions = <ShippingOptionModel>[].obs;
  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxList<VoucherModel> availableVouchers = <VoucherModel>[].obs;

  // Message for seller
  final RxString messageForSeller = ''.obs;

  // Loading states
  final RxBool isCreatingOrder = false.obs;

  // Payment calculation
  final RxDouble subtotalOrder = 0.0.obs;
  final RxDouble subtotalShipping = 0.0.obs;
  final RxDouble serviceFee = 0.0.obs;
  final RxDouble discount = 0.0.obs;
  final RxDouble totalPayment = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Get book from arguments
    final BookModel? book = Get.arguments as BookModel?;
    
    if (book != null) {
      // Create checkout item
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
      // Load address
      final addressResult = await _checkoutRepository.getDefaultAddress();
      addressResult.fold(
        (error) => errorMessage.value = error.message,
        (address) => shippingAddress.value = address,
      );

      // Load shipping options
      if (checkoutItem.value != null) {
        final shippingResult = await _checkoutRepository.getShippingOptions(
          checkoutItem.value!.book.sellerId,
        );
        shippingResult.fold(
          (error) {},
          (options) {
            availableShippingOptions.value = options;
            // Select first option as default
            if (options.isNotEmpty) {
              selectedShipping.value = options.first;
            }
          },
        );
      }

      // Load payment methods
      final paymentResult = await _checkoutRepository.getPaymentMethods();
      paymentResult.fold(
        (error) {},
        (methods) {
          paymentMethods.value = methods;
          
          // Ensure QRIS exists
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
          
          // Ensure COD exists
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
          
          // Select first payment method as default
          if (paymentMethods.isNotEmpty) {
            selectedPaymentMethod.value = paymentMethods.first;
          }
        },
      );

      // Load available vouchers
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

    // Calculate discount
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
    Get.toNamed('/address-selection');
  }

  void updateMessageForSeller(String message) {
    messageForSeller.value = message;
  }

  Future<void> applyVoucherCode(String code) async {
    if (code.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Kode voucher tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final result = await _checkoutRepository.validateVoucherCode(code);

    result.fold(
      (error) {
        Get.snackbar(
          'Error',
          error.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (voucher) {
        // Check minimum purchase
        if (subtotalOrder.value < voucher.minPurchase) {
          Get.snackbar(
            'Error',
            'Minimum pembelian untuk voucher ini adalah Rp${voucher.minPurchase.toInt()}',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        appliedVoucher.value = voucher;
        calculatePayment();
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Berhasil',
          'Voucher berhasil diterapkan',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  void applyVoucher(VoucherModel voucher) {
    // Check minimum purchase
    if (subtotalOrder.value < voucher.minPurchase) {
      Get.snackbar(
        'Error',
        'Minimum pembelian untuk voucher ini adalah Rp${voucher.minPurchase.toInt()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    appliedVoucher.value = voucher;
    calculatePayment();
    Get.back(); // Close bottom sheet
    Get.snackbar(
      'Berhasil',
      'Voucher berhasil diterapkan',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void removeVoucher() {
    appliedVoucher.value = null;
    calculatePayment();
  }

  Future<void> createOrder() async {
    if (checkoutItem.value == null) return;
    if (shippingAddress.value == null) {
      Get.snackbar('Error', 'Alamat pengiriman belum dipilih');
      return;
    }
    if (selectedShipping.value == null) {
      Get.snackbar('Error', 'Metode pengiriman belum dipilih');
      return;
    }
    if (selectedPaymentMethod.value == null) {
      Get.snackbar('Error', 'Metode pembayaran belum dipilih');
      return;
    }

    // Check if payment method is Saldo and balance is insufficient
    if (selectedPaymentMethod.value!.name == 'Saldo') {
      final balance = selectedPaymentMethod.value!.balance ?? 0.0;
      if (balance < totalPayment.value) {
        Get.snackbar(
          'Error',
          'Saldo tidak mencukupi. Silakan pilih metode pembayaran lain.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    isCreatingOrder.value = true;

    final orderData = {
      'item': checkoutItem.value!.toJson(),
      'address_id': shippingAddress.value!.id,
      'shipping_option_id': selectedShipping.value!.id,
      'payment_method_id': selectedPaymentMethod.value!.id,
      'voucher_id': appliedVoucher.value?.id,
      'message_for_seller': messageForSeller.value,
      'subtotal': subtotalOrder.value,
      'shipping_cost': subtotalShipping.value,
      'service_fee': serviceFee.value,
      'discount': discount.value,
      'total': totalPayment.value,
      'created_at': DateTime.now().toIso8601String(),
    };

    final result = await _checkoutRepository.createOrder(
      addressId: shippingAddress.value!.id,
      shippingOptionId: selectedShipping.value!.id,
      paymentMethodId: selectedPaymentMethod.value!.id,
      orderData: orderData,
    );

    isCreatingOrder.value = false;

    result.fold(
      (error) {
        Get.snackbar(
          'Error',
          error.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (orderId) {
        Get.snackbar(
          'Berhasil',
          'Pesanan berhasil dibuat',
          snackPosition: SnackPosition.BOTTOM,
        );
        
        // Navigate back or to order detail
        Get.back();
      },
    );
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
    // Navigate to payment methods selection
    // For now, handled in bottom sheet
  }
}
