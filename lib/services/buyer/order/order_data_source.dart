import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/order_model.dart';

class OrderDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Either<ErrorResponse, List<OrderModel>>> getOrders({
    String? userId,
    OrderStatus? status,
  }) async {
    try {
      if (userId == null || userId.isEmpty) {
        return const Right([]);
      }

      Query query = _firestore.collection('orders')
          .where('user_id', isEqualTo: userId);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      QuerySnapshot querySnapshot;
      try {
        querySnapshot = await query.orderBy('created_at', descending: true).get();
      } catch (e) {
        print('OrderBy failed (missing index?), fetching without order: $e');
        querySnapshot = await query.get();
      }

      final List<OrderModel> orders = [];
      for (var doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          final orderJson = _prepareOrderJson(doc.id, data);
          orders.add(OrderModel.fromJson(orderJson));
        } catch (e) {
          print('Error parsing order ${doc.id}: $e');
          continue;
        }
      }

      return Right(orders);
    } catch (e) {
      print('Error loading orders: $e');
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat pesanan'));
    }
  }

  Future<Either<ErrorResponse, OrderModel>> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
      }

      final data = doc.data()!;
      final orderJson = _prepareOrderJson(doc.id, data);
      return Right(OrderModel.fromJson(orderJson));
    } catch (e) {
      return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
    }
  }

  Future<Either<ErrorResponse, bool>> cancelOrder(String orderId, {String? reason}) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'cancellation_reason': reason ?? 'Dibatalkan oleh pembeli',
        'cancelled_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      await _unmarkBookAsOrdered(orderId);

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membatalkan pesanan'));
    }
  }

  Future<Either<ErrorResponse, bool>> confirmOrder(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'confirmed',
        'updated_at': FieldValue.serverTimestamp(),
      });
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengkonfirmasi pesanan'));
    }
  }

  Future<Either<ErrorResponse, bool>> confirmReceived(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'completed',
        'completed_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengkonfirmasi pesanan'));
    }
  }

  Future<void> _unmarkBookAsOrdered(String orderId) async {
    try {
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();
      if (orderDoc.exists) {
        final data = orderDoc.data()!;
        final item = data['item'] as Map<String, dynamic>?;
        if (item != null) {
          final book = item['book'] as Map<String, dynamic>?;
          if (book != null) {
            final bookId = book['id'] as String?;
            if (bookId != null && bookId.isNotEmpty) {
              await _firestore.collection('books').doc(bookId).update({
                'is_ordered': false,
                'ordered_by': null,
              });
            }
          }
        }
      }
    } catch (e) {
      print('Error unmarking book as ordered: $e');
    }
  }

  Map<String, dynamic> _prepareOrderJson(String docId, Map<String, dynamic> data) {
    final orderJson = <String, dynamic>{
      ...data,
      'id': docId,
    };

    orderJson['created_at'] = _timestampToString(data['created_at']);
    orderJson['updated_at'] = _timestampToString(data['updated_at'] ?? data['created_at']);

    if (data['completed_at'] != null) {
      orderJson['completed_at'] = _timestampToString(data['completed_at']);
    }
    if (data['cancelled_at'] != null) {
      orderJson['cancelled_at'] = _timestampToString(data['cancelled_at']);
    }

    return orderJson;
  }

  String _timestampToString(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    }
    return value?.toString() ?? DateTime.now().toIso8601String();
  }
}
