import 'package:dartz/dartz.dart';
import '../lib/model/error_response.dart';
import 'model/shipping_address_model.dart';
import 'model/shipping_option_model.dart';
import 'model/payment_method_model.dart';
import 'model/voucher_model.dart';

class CheckoutDataSource {
  // Get user's default shipping address
  Future<Either<ErrorResponse, ShippingAddressModel>> getDefaultAddress() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final address = ShippingAddressModel(
        id: 'address1',
        userId: 'user1',
        recipientName: 'Indah Githa',
        phoneNumber: '+62 878 6353 9982',
        address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6, Tulusrejo (Pagar Hitam), LOWOKWARU',
        city: 'KOTA MALANG',
        province: 'JAWA TIMUR',
        postalCode: '65141',
        isDefault: true,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 5)),
      );

      return Right(address);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat alamat pengiriman'));
    }
  }

  // Get all user addresses
  Future<Either<ErrorResponse, List<ShippingAddressModel>>> getUserAddresses() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final addresses = [
        ShippingAddressModel(
          id: 'address1',
          userId: 'user1',
          recipientName: 'Indah Githa',
          phoneNumber: '+62 878 6353 9982',
          address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6, Tulusrejo (Pagar Hitam), LOWOKWARU',
          city: 'KOTA MALANG',
          province: 'JAWA TIMUR',
          postalCode: '65141',
          isDefault: true,
          createdAt: now.subtract(const Duration(days: 30)),
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
        ShippingAddressModel(
          id: 'address2',
          userId: 'user1',
          recipientName: 'Indah Githa',
          phoneNumber: '+62 812 3456 7890',
          address: 'Jalan Raya Solo No. 123, Karanganyar',
          city: 'SURAKARTA',
          province: 'JAWA TENGAH',
          postalCode: '57100',
          isDefault: false,
          createdAt: now.subtract(const Duration(days: 60)),
          updatedAt: now.subtract(const Duration(days: 20)),
        ),
      ];

      return Right(addresses);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat alamat'));
    }
  }

  // Get available shipping options for a seller
  Future<Either<ErrorResponse, List<ShippingOptionModel>>> getShippingOptions(String sellerId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final shippingOptions = [
        ShippingOptionModel(
          id: 'shipping1',
          sellerId: sellerId,
          courierName: 'GoSend',
          serviceName: 'Ekonomis',
          serviceType: 'instant',
          price: 10000,
          estimatedDaysMin: 0,
          estimatedDaysMax: 1,
          description: 'Pengiriman dalam kota, estimasi tiba hari ini atau besok',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping2',
          sellerId: sellerId,
          courierName: 'GoSend',
          serviceName: 'Same Day',
          serviceType: 'same_day',
          price: 15000,
          estimatedDaysMin: 0,
          estimatedDaysMax: 0,
          description: 'Pengiriman di hari yang sama',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping3',
          sellerId: sellerId,
          courierName: 'JNE',
          serviceName: 'Reguler',
          serviceType: 'regular',
          price: 8000,
          estimatedDaysMin: 2,
          estimatedDaysMax: 4,
          description: 'Pengiriman reguler antar kota',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping4',
          sellerId: sellerId,
          courierName: 'JNE',
          serviceName: 'YES',
          serviceType: 'express',
          price: 12000,
          estimatedDaysMin: 1,
          estimatedDaysMax: 2,
          description: 'Pengiriman express antar kota',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping5',
          sellerId: sellerId,
          courierName: 'SiCepat',
          serviceName: 'Reguler',
          serviceType: 'regular',
          price: 7500,
          estimatedDaysMin: 2,
          estimatedDaysMax: 3,
          description: 'Layanan reguler ekonomis',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping6',
          sellerId: sellerId,
          courierName: 'SiCepat',
          serviceName: 'BEST',
          serviceType: 'express',
          price: 11000,
          estimatedDaysMin: 1,
          estimatedDaysMax: 2,
          description: 'Layanan express terjamin',
          isAvailable: true,
        ),
        ShippingOptionModel(
          id: 'shipping7',
          sellerId: sellerId,
          courierName: 'J&T',
          serviceName: 'Reguler',
          serviceType: 'regular',
          price: 7000,
          estimatedDaysMin: 2,
          estimatedDaysMax: 4,
          description: 'Pengiriman reguler ekonomis',
          isAvailable: true,
        ),
      ];

      return Right(shippingOptions);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat opsi pengiriman'));
    }
  }

  // Get available payment methods
  Future<Either<ErrorResponse, List<PaymentMethodModel>>> getPaymentMethods() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final paymentMethods = [
        PaymentMethodModel(
          id: 'payment1',
          name: 'Saldo',
          type: 'wallet',
          iconUrl: '',
          accountNumber: null,
          balance: 30000,
          isActive: true,
        ),
        PaymentMethodModel(
          id: 'payment2',
          name: 'DANA',
          type: 'e_wallet',
          iconUrl: '',
          accountNumber: null,
          balance: null,
          isActive: true,
        ),
        PaymentMethodModel(
          id: 'payment3',
          name: 'Gopay',
          type: 'e_wallet',
          iconUrl: '',
          accountNumber: null,
          balance: null,
          isActive: true,
        ),
        PaymentMethodModel(
          id: 'payment4',
          name: 'OVO',
          type: 'e_wallet',
          iconUrl: '',
          accountNumber: null,
          balance: null,
          isActive: true,
        ),
        PaymentMethodModel(
          id: 'payment5',
          name: 'ShopeePay',
          type: 'e_wallet',
          iconUrl: '',
          accountNumber: null,
          balance: null,
          isActive: true,
        ),
        PaymentMethodModel(
          id: 'payment6',
          name: 'Transfer Bank',
          type: 'bank_transfer',
          iconUrl: '',
          accountNumber: null,
          balance: null,
          isActive: true,
        ),
      ];

      return Right(paymentMethods);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat metode pembayaran'));
    }
  }

  // Get available vouchers
  Future<Either<ErrorResponse, List<VoucherModel>>> getAvailableVouchers() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final vouchers = [
        VoucherModel(
          id: 'voucher1',
          code: 'WELCOME10',
          title: 'Diskon 10% untuk Pengguna Baru',
          description: 'Dapatkan diskon 10% untuk pembelian pertama Anda',
          discountType: 'percentage',
          discountValue: 10,
          maxDiscount: 50000,
          minPurchase: 0,
          validFrom: now.subtract(const Duration(days: 30)),
          validUntil: now.add(const Duration(days: 30)),
          isActive: true,
          usedCount: 0,
          maxUsage: 1,
        ),
        VoucherModel(
          id: 'voucher2',
          code: 'BOOK5K',
          title: 'Potongan Rp5.000',
          description: 'Diskon Rp5.000 untuk pembelian buku',
          discountType: 'fixed',
          discountValue: 5000,
          maxDiscount: null,
          minPurchase: 20000,
          validFrom: now.subtract(const Duration(days: 10)),
          validUntil: now.add(const Duration(days: 20)),
          isActive: true,
          usedCount: 0,
          maxUsage: null,
        ),
        VoucherModel(
          id: 'voucher3',
          code: 'FREESHIP',
          title: 'Gratis Ongkir',
          description: 'Gratis ongkir untuk pembelian minimal Rp50.000',
          discountType: 'shipping',
          discountValue: 100,
          maxDiscount: 15000,
          minPurchase: 50000,
          validFrom: now.subtract(const Duration(days: 5)),
          validUntil: now.add(const Duration(days: 15)),
          isActive: true,
          usedCount: 2,
          maxUsage: 5,
        ),
      ];

      return Right(vouchers);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat voucher'));
    }
  }

  // Validate voucher code
  Future<Either<ErrorResponse, VoucherModel>> validateVoucherCode(String code) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final vouchersResult = await getAvailableVouchers();

      return vouchersResult.fold(
        (error) => Left(error),
        (vouchers) {
          final voucher = vouchers.firstWhere(
            (v) => v.code.toUpperCase() == code.toUpperCase(),
            orElse: () => throw Exception('Voucher tidak ditemukan'),
          );

          if (!voucher.isValid) {
            return Left(ErrorResponse(code: 400, message: 'Voucher tidak valid atau sudah kadaluarsa'));
          }

          return Right(voucher);
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 404, message: 'Kode voucher tidak valid'));
    }
  }

  // Create order
  Future<Either<ErrorResponse, String>> createOrder({
    required String addressId,
    required String shippingOptionId,
    required String paymentMethodId,
    required Map<String, dynamic> orderData,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      // Simulate order creation
      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';

      return Right(orderId);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membuat pesanan'));
    }
  }
}
