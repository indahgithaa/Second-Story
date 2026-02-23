import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/shipping_address_model.dart';
import 'model/shipping_option_model.dart';
import 'model/payment_method_model.dart';
import 'model/voucher_model.dart';

class CheckoutDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<Either<ErrorResponse, ShippingAddressModel>> getDefaultAddress() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final address = ShippingAddressModel(
        id: 'address1',
        userId: 'user1',
        recipientName: 'Indah Githa',
        phoneNumber: '(+62) 878-6353-3982',
        address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6, Tulusrejo (Pagar Hitam)',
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

  Future<Either<ErrorResponse, List<ShippingAddressModel>>> getUserAddresses() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final addresses = [
        ShippingAddressModel(
          id: 'address1',
          userId: 'user1',
          recipientName: 'Indah Githa',
          phoneNumber: '(+62) 878-6353-3982',
          address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6, Tulusrejo (Pagar Hitam)',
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
          phoneNumber: '(+62) 878-6353-3982',
          address: 'Gedung F Filkom Universitas Brawijaya, Jalan Veteran No. 8, Ketawanggede',
          city: 'KOTA MALANG',
          province: 'JAWA TIMUR',
          postalCode: '65145',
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

  Future<Either<ErrorResponse, List<ShippingOptionModel>>> getShippingOptions(String sellerId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final shippingOptions = [
        ShippingOptionModel(
          id: 'anteraja_reg',
          sellerId: sellerId,
          courierName: 'Anteraja',
          serviceName: 'Anteraja Regular',
          serviceType: 'regular',
          price: 10000,
          estimatedDaysMin: 2,
          estimatedDaysMax: 2,
          description: 'Layanan reguler Anteraja',
          isAvailable: true,
        ),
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

  Future<Either<ErrorResponse, List<PaymentMethodModel>>> getPaymentMethods() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final paymentMethods = [
        PaymentMethodModel(
          id: 'payment_cod',
          name: 'COD (Cash on Delivery)',
          type: 'cod',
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

  Future<Either<ErrorResponse, List<VoucherModel>>> getAvailableVouchers() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final now = DateTime.now();

      final vouchers = [
        VoucherModel(
          id: 'voucher_10persen',
          code: 'HEMAT10',
          title: 'Diskon 10%',
          description: 'Diskon 10% untuk semua produk (maksimal Rp50.000)',
          discountType: 'percentage',
          discountValue: 10,
          maxDiscount: 50000,
          minPurchase: 100000,
          validFrom: DateTime.parse('2025-01-01T00:00:00.000'),
          validUntil: DateTime.parse('2025-12-31T23:59:59.000'),
          isActive: true,
          usedCount: 0,
          maxUsage: 1000,
        ),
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

  Future<Either<ErrorResponse, String>> createOrder({
    required String addressId,
    required String shippingOptionId,
    required String paymentMethodId,
    required Map<String, dynamic> orderData,
  }) async {
    try {
      final docRef = await _firestore.collection('orders').add({
        ...orderData,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      final item = orderData['item'] as Map<String, dynamic>?;
      if (item != null) {
        final book = item['book'] as Map<String, dynamic>?;
        if (book != null) {
          final bookId = book['id'] as String?;
          if (bookId != null && bookId.isNotEmpty) {
            await _firestore.collection('books').doc(bookId).update({
              'is_ordered': true,
              'ordered_by': orderData['user_id'],
            });
          }
        }
      }

      return Right(docRef.id);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membuat pesanan: ${e.toString()}'));
    }
  }
}
