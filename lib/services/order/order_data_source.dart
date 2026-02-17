import 'package:dartz/dartz.dart';
import '../lib/model/error_response.dart';
import 'model/order_model.dart';
import '../book/model/book_model.dart';
import '../checkout/model/shipping_address_model.dart';

class OrderDataSource {
  Future<Either<ErrorResponse, List<OrderModel>>> getOrders({
    String? userId,
    OrderStatus? status,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final now = DateTime.now();

      // Dummy data dari berbagai toko
      final allOrders = [
        // Order 1 - Completed
        OrderModel(
          id: 'order1',
          userId: userId ?? 'user1',
          sellerId: 'seller1',
          sellerName: 'Toko Buku Bekas',
          sellerAvatar: null,
          status: OrderStatus.completed,
          item: OrderItemModel(
            id: 'item1',
            book: BookModel(
              id: 'book1',
              sellerId: 'seller1',
              title: 'Harry Potter and the Philosopher\'s Stone',
              author: 'J.K. Rowling',
              description: 'Buku bekas kondisi baik',
              price: 85000,
              conditionLevel: 'B',
              genre: 'Fantasy',
              status: 'Sold',
              viewsCount: 250,
              createdAt: now.subtract(const Duration(days: 45)),
              updatedAt: now.subtract(const Duration(days: 12)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 85000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'address1',
            userId: userId ?? 'user1',
            recipientName: 'Indah Githa',
            phoneNumber: '(+62) 878-6353-3982',
            address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6',
            city: 'KOTA MALANG',
            province: 'JAWA TIMUR',
            postalCode: '65141',
            isDefault: true,
            createdAt: now.subtract(const Duration(days: 30)),
            updatedAt: now.subtract(const Duration(days: 5)),
          ),
          shippingMethod: 'JNE Reguler',
          shippingCost: 12000,
          paymentMethod: 'DANA',
          subtotal: 85000,
          serviceFee: 1000,
          discount: 5000,
          total: 93000,
          createdAt: now.subtract(const Duration(days: 12)),
          updatedAt: now.subtract(const Duration(days: 5)),
          completedAt: now.subtract(const Duration(days: 5)),
          trackingNumber: 'JNE123456789',
        ),

        // Order 2 - Shipped
        OrderModel(
          id: 'order2',
          userId: userId ?? 'user1',
          sellerId: 'seller2',
          sellerName: 'Pustaka Jaya',
          sellerAvatar: null,
          status: OrderStatus.shipped,
          item: OrderItemModel(
            id: 'item2',
            book: BookModel(
              id: 'book2',
              sellerId: 'seller2',
              title: 'The Great Gatsby',
              author: 'F. Scott Fitzgerald',
              description: 'Classic literature dalam kondisi sangat baik',
              price: 65000,
              conditionLevel: 'A',
              genre: 'Classic',
              status: 'Sold',
              viewsCount: 180,
              createdAt: now.subtract(const Duration(days: 30)),
              updatedAt: now.subtract(const Duration(days: 3)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 65000,
          ),
          shippingAddress: ShippingAddressModel(
            id: 'address1',
            userId: userId ?? 'user1',
            recipientName: 'Indah Githa',
            phoneNumber: '(+62) 878-6353-3982',
            address: 'BIGIO.ID, Jalan Soekarno Hatta Indah IV No. 6',
            city: 'KOTA MALANG',
            province: 'JAWA TIMUR',
            postalCode: '65141',
            isDefault: true,
            createdAt: now.subtract(const Duration(days: 30)),
            updatedAt: now.subtract(const Duration(days: 5)),
          ),
          shippingMethod: 'SiCepat REG',
          shippingCost: 10000,
          paymentMethod: 'Saldo',
          subtotal: 65000,
          serviceFee: 1000,
          discount: 0,
          total: 76000,
          createdAt: now.subtract(const Duration(days: 3)),
          updatedAt: now.subtract(const Duration(days: 1)),
          trackingNumber: 'SICEPAT987654321',
        ),

        // Order 3 - Packing
        OrderModel(
          id: 'order3',
          userId: userId ?? 'user1',
          sellerId: 'seller3',
          sellerName: 'Book Corner',
          sellerAvatar: null,
          status: OrderStatus.packing,
          item: OrderItemModel(
            id: 'item3',
            book: BookModel(
              id: 'book3',
              sellerId: 'seller3',
              title: '1984',
              author: 'George Orwell',
              description: 'Dystopian novel klasik',
              price: 72000,
              conditionLevel: 'B',
              genre: 'Fiction',
              status: 'Sold',
              viewsCount: 320,
              createdAt: now.subtract(const Duration(days: 20)),
              updatedAt: now.subtract(const Duration(days: 2)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 72000,
          ),
          shippingMethod: 'J&T Express',
          shippingCost: 11000,
          paymentMethod: 'E-Wallet',
          subtotal: 72000,
          serviceFee: 1000,
          discount: 3000,
          total: 81000,
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(hours: 6)),
        ),

        // Order 4 - Pending
        OrderModel(
          id: 'order4',
          userId: userId ?? 'user1',
          sellerId: 'seller4',
          sellerName: 'Novel Store',
          sellerAvatar: null,
          status: OrderStatus.pending,
          item: OrderItemModel(
            id: 'item4',
            book: BookModel(
              id: 'book4',
              sellerId: 'seller4',
              title: 'To Kill a Mockingbird',
              author: 'Harper Lee',
              description: 'Kondisi mulus seperti baru',
              price: 78000,
              conditionLevel: 'A',
              genre: 'Classic',
              status: 'Sold',
              viewsCount: 210,
              createdAt: now.subtract(const Duration(days: 15)),
              updatedAt: now.subtract(const Duration(hours: 12)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 78000,
          ),
          shippingMethod: 'Ninja Xpress',
          shippingCost: 9000,
          paymentMethod: 'Saldo',
          subtotal: 78000,
          serviceFee: 1000,
          discount: 0,
          total: 88000,
          createdAt: now.subtract(const Duration(hours: 12)),
          updatedAt: now.subtract(const Duration(hours: 12)),
        ),

        // Order 5 - Unpaid
        OrderModel(
          id: 'order5',
          userId: userId ?? 'user1',
          sellerId: 'seller5',
          sellerName: 'Gramedia Second',
          sellerAvatar: null,
          status: OrderStatus.unpaid,
          item: OrderItemModel(
            id: 'item5',
            book: BookModel(
              id: 'book5',
              sellerId: 'seller5',
              title: 'Pride and Prejudice',
              author: 'Jane Austen',
              description: 'Classic romance novel',
              price: 55000,
              conditionLevel: 'C',
              genre: 'Romance',
              status: 'Reserved',
              viewsCount: 145,
              createdAt: now.subtract(const Duration(days: 10)),
              updatedAt: now.subtract(const Duration(hours: 2)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 55000,
          ),
          shippingMethod: 'GoSend',
          shippingCost: 15000,
          paymentMethod: 'COD',
          subtotal: 55000,
          serviceFee: 1000,
          discount: 2000,
          total: 69000,
          createdAt: now.subtract(const Duration(hours: 2)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),

        // Order 6 - Cancelled
        OrderModel(
          id: 'order6',
          userId: userId ?? 'user1',
          sellerId: 'seller6',
          sellerName: 'Second Hand Books',
          sellerAvatar: null,
          status: OrderStatus.cancelled,
          item: OrderItemModel(
            id: 'item6',
            book: BookModel(
              id: 'book6',
              sellerId: 'seller6',
              title: 'The Hobbit',
              author: 'J.R.R. Tolkien',
              description: 'Petualangan fantasi epik',
              price: 92000,
              conditionLevel: 'B',
              genre: 'Fantasy',
              status: 'Available',
              viewsCount: 380,
              createdAt: now.subtract(const Duration(days: 25)),
              updatedAt: now.subtract(const Duration(days: 8)),
              coverImageUrl: null,
            ),
            quantity: 1,
            price: 92000,
          ),
          shippingMethod: 'JNE YES',
          shippingCost: 18000,
          paymentMethod: 'DANA',
          subtotal: 92000,
          serviceFee: 1000,
          discount: 0,
          total: 111000,
          createdAt: now.subtract(const Duration(days: 8)),
          updatedAt: now.subtract(const Duration(days: 8)),
          cancelledAt: now.subtract(const Duration(days: 8)),
        ),
      ];

      // Filter by status if provided
      List<OrderModel> filteredOrders = allOrders;
      if (status != null) {
        filteredOrders = allOrders.where((order) => order.status == status).toList();
      }

      // Sort by created date (newest first)
      filteredOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return Right(filteredOrders);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat pesanan'));
    }
  }

  Future<Either<ErrorResponse, OrderModel>> getOrderById(String orderId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final ordersResult = await getOrders();
      return ordersResult.fold(
        (error) => Left(error),
        (orders) {
          final order = orders.firstWhere(
            (o) => o.id == orderId,
            orElse: () => throw Exception('Order not found'),
          );
          return Right(order);
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
    }
  }

  Future<Either<ErrorResponse, bool>> cancelOrder(String orderId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membatalkan pesanan'));
    }
  }

  Future<Either<ErrorResponse, bool>> confirmReceived(String orderId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengkonfirmasi pesanan'));
    }
  }
}
