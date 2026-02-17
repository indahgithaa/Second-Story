import 'package:dartz/dartz.dart';
import '../../lib/model/error_response.dart';
import '../../order/model/order_model.dart';
import '../../book/model/book_model.dart';
import '../../checkout/model/shipping_address_model.dart';

class SellerOrderDataSource {
  /// Get orders for a specific seller/store
  Future<Either<ErrorResponse, List<OrderModel>>> getSellerOrders({
    required String storeId,
    OrderStatus? status,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final now = DateTime.now();
      
      final allOrders = [
        // Belum Bayar
        OrderModel(
          id: '#250722S4HQ7TGC',
          userId: 'user_001',
          sellerId: storeId,
          status: OrderStatus.unpaid,
          item: OrderItemModel(
            id: 'item_001',
            book: BookModel(
              id: 'book_001',
              sellerId: storeId,
              title: 'Harry Potter dan Batu Bertuah',
              author: 'J.K. Rowling',
              price: 45000,
              conditionLevel: 'Seperti Baru',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1474154022i/3.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 45000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_001',
            userId: 'user_001',
            recipientName: 'Budi Santoso',
            phoneNumber: '081234567890',
            address: 'Jl. Sudirman No. 123',
            city: 'Jakarta Selatan',
            province: 'DKI Jakarta',
            postalCode: '12190',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE REG',
          shippingCost: 15000,
          paymentMethod: 'Transfer Bank',
          subtotal: 45000,
          serviceFee: 2000,
          discount: 0,
          total: 62000,
          createdAt: now.subtract(const Duration(hours: 2)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        
        // Perlu Dikonfirmasi
        OrderModel(
          id: '#250718S3XY9ZAB',
          userId: 'user_002',
          sellerId: storeId,
          status: OrderStatus.pending,
          item: OrderItemModel(
            id: 'item_002',
            book: BookModel(
              id: 'book_002',
              sellerId: storeId,
              title: 'Sikat Sepatu Multifungsi dengan Lubang',
              author: 'Unknown',
              price: 20000,
              conditionLevel: 'Baru',
              coverImageUrl: null,
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 20000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_002',
            userId: 'user_002',
            recipientName: 'Siti Nurhaliza',
            phoneNumber: '082345678901',
            address: 'Jl. Gatot Subroto No. 45',
            city: 'Bandung',
            province: 'Jawa Barat',
            postalCode: '40262',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE REG',
          shippingCost: 12000,
          paymentMethod: 'Transfer Bank',
          subtotal: 20000,
          serviceFee: 1000,
          discount: 0,
          total: 33000,
          messageForSeller: 'Mohon kirim / arrange pickup sebelum 23 Jul 2025 untuk menghindari keterlambatan pengiriman.',
          createdAt: now.subtract(const Duration(hours: 5)),
          updatedAt: now.subtract(const Duration(hours: 5)),
        ),
        
        OrderModel(
          id: '#250717S2MN4KLM',
          userId: 'user_003',
          sellerId: storeId,
          status: OrderStatus.pending,
          item: OrderItemModel(
            id: 'item_003',
            book: BookModel(
              id: 'book_003',
              sellerId: storeId,
              title: 'Laskar Pelangi',
              author: 'Andrea Hirata',
              price: 65000,
              conditionLevel: 'Baik',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1388193878i/1362193.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 65000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_003',
            userId: 'user_003',
            recipientName: 'Ahmad Rifai',
            phoneNumber: '083456789012',
            address: 'Jl. Ahmad Yani No. 78',
            city: 'Surabaya',
            province: 'Jawa Timur',
            postalCode: '60234',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'SiCepat REG',
          shippingCost: 18000,
          paymentMethod: 'Transfer Bank',
          subtotal: 65000,
          serviceFee: 3000,
          discount: 0,
          total: 86000,
          createdAt: now.subtract(const Duration(hours: 8)),
          updatedAt: now.subtract(const Duration(hours: 8)),
        ),
        
        // Perlu Dikirim
        OrderModel(
          id: '#250716S1PQ5RST',
          userId: 'user_004',
          sellerId: storeId,
          status: OrderStatus.packing,
          item: OrderItemModel(
            id: 'item_004',
            book: BookModel(
              id: 'book_004',
              sellerId: storeId,
              title: 'Bumi Manusia',
              author: 'Pramoedya Ananta Toer',
              price: 75000,
              conditionLevel: 'Seperti Baru',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1398034075i/1398034.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 75000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_004',
            userId: 'user_004',
            recipientName: 'Dewi Lestari',
            phoneNumber: '084567890123',
            address: 'Jl. Diponegoro No. 56',
            city: 'Yogyakarta',
            province: 'DI Yogyakarta',
            postalCode: '55221',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE YES',
          shippingCost: 25000,
          paymentMethod: 'Transfer Bank',
          subtotal: 75000,
          serviceFee: 3500,
          discount: 0,
          total: 103500,
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        
        // Dikirim
        OrderModel(
          id: '#250715S9UV6WXY',
          userId: 'user_005',
          sellerId: storeId,
          status: OrderStatus.shipped,
          item: OrderItemModel(
            id: 'item_005',
            book: BookModel(
              id: 'book_005',
              sellerId: storeId,
              title: 'Ronggeng Dukuh Paruk',
              author: 'Ahmad Tohari',
              price: 55000,
              conditionLevel: 'Baik',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1458115743i/2998613.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 55000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_005',
            userId: 'user_005',
            recipientName: 'Fitri Handayani',
            phoneNumber: '085678901234',
            address: 'Jl. Pahlawan No. 89',
            city: 'Semarang',
            province: 'Jawa Tengah',
            postalCode: '50134',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE REG',
          shippingCost: 16000,
          paymentMethod: 'Transfer Bank',
          subtotal: 55000,
          serviceFee: 2500,
          discount: 0,
          total: 73500,
          trackingNumber: 'JP123456789ID',
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        
        OrderModel(
          id: '#250714S8CD7EFG',
          userId: 'user_006',
          sellerId: storeId,
          status: OrderStatus.shipped,
          item: OrderItemModel(
            id: 'item_006',
            book: BookModel(
              id: 'book_006',
              sellerId: storeId,
              title: 'Negeri 5 Menara',
              author: 'Ahmad Fuadi',
              price: 68000,
              conditionLevel: 'Seperti Baru',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1320527613i/7346208.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 68000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_006',
            userId: 'user_006',
            recipientName: 'Hendra Gunawan',
            phoneNumber: '086789012345',
            address: 'Jl. Veteran No. 34',
            city: 'Malang',
            province: 'Jawa Timur',
            postalCode: '65112',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'SiCepat HALU',
          shippingCost: 20000,
          paymentMethod: 'Transfer Bank',
          subtotal: 68000,
          serviceFee: 3000,
          discount: 0,
          total: 91000,
          trackingNumber: 'SC987654321ID',
          createdAt: now.subtract(const Duration(days: 3)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        
        // Selesai
        OrderModel(
          id: '#250708S7HI8JKL',
          userId: 'user_007',
          sellerId: storeId,
          status: OrderStatus.completed,
          item: OrderItemModel(
            id: 'item_007',
            book: BookModel(
              id: 'book_007',
              sellerId: storeId,
              title: 'Perahu Kertas',
              author: 'Dee Lestari',
              price: 58000,
              conditionLevel: 'Baik',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1313739714i/9428812.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 58000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_007',
            userId: 'user_007',
            recipientName: 'Indah Permata',
            phoneNumber: '087890123456',
            address: 'Jl. Merdeka No. 12',
            city: 'Denpasar',
            province: 'Bali',
            postalCode: '80114',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE REG',
          shippingCost: 22000,
          paymentMethod: 'Transfer Bank',
          subtotal: 58000,
          serviceFee: 2800,
          discount: 0,
          total: 82800,
          createdAt: now.subtract(const Duration(days: 10)),
          updatedAt: now.subtract(const Duration(days: 3)),
          completedAt: now.subtract(const Duration(days: 3)),
        ),
        
        // Pembatalan
        OrderModel(
          id: '#250705S6MN9OPQ',
          userId: 'user_008',
          sellerId: storeId,
          status: OrderStatus.cancelled,
          item: OrderItemModel(
            id: 'item_008',
            book: BookModel(
              id: 'book_008',
              sellerId: storeId,
              title: 'Sang Pemimpi',
              author: 'Andrea Hirata',
              price: 62000,
              conditionLevel: 'Baik',
              coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1320433673i/2827614.jpg',
              createdAt: now,
              updatedAt: now,
            ),
            quantity: 1,
            price: 62000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'addr_008',
            userId: 'user_008',
            recipientName: 'Joko Widodo',
            phoneNumber: '088901234567',
            address: 'Jl. Pemuda No. 67',
            city: 'Solo',
            province: 'Jawa Tengah',
            postalCode: '57126',
            createdAt: now,
            updatedAt: now,
          ),
          shippingMethod: 'JNE REG',
          shippingCost: 14000,
          paymentMethod: 'Transfer Bank',
          subtotal: 62000,
          serviceFee: 3000,
          discount: 0,
          total: 79000,
          messageForSeller: 'Maaf, saya ingin membatalkan pesanan ini karena salah pesan.',
          createdAt: now.subtract(const Duration(days: 5)),
          updatedAt: now.subtract(const Duration(days: 4)),
          cancelledAt: now.subtract(const Duration(days: 4)),
        ),
      ];
      
      // Filter by status if provided
      final filteredOrders = status != null
          ? allOrders.where((order) => order.status == status).toList()
          : allOrders;
      
      return Right(filteredOrders);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Get a specific order by ID
  Future<Either<ErrorResponse, OrderModel>> getSellerOrderById({
    required String storeId,
    required String orderId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final ordersResult = await getSellerOrders(storeId: storeId);
      
      return ordersResult.fold(
        (error) => Left(error),
        (orders) {
          try {
            final order = orders.firstWhere((o) => o.id == orderId);
            return Right(order);
          } catch (e) {
            return Left(ErrorResponse(
              code: 404,
              message: 'Pesanan tidak ditemukan',
            ));
          }
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Confirm an order (change status from pending to packing)
  Future<Either<ErrorResponse, bool>> confirmOrder({
    required String storeId,
    required String orderId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual confirmation logic
      // This would update the order status in the backend
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Mark order as shipped
  Future<Either<ErrorResponse, bool>> shipOrder({
    required String storeId,
    required String orderId,
    required String trackingNumber,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual shipping logic
      // This would update the order status and add tracking number
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Cancel an order
  Future<Either<ErrorResponse, bool>> cancelOrderBySeller({
    required String storeId,
    required String orderId,
    required String reason,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual cancellation logic
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
