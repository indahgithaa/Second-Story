import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';

class SellerOrderDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Either<ErrorResponse, List<OrderModel>>> getSellerOrders({
    required String storeId,
    OrderStatus? status,
  }) async {
    try {
      Query query = _firestore.collection('orders')
          .where('seller_id', isEqualTo: storeId);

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
          print('Error parsing seller order ${doc.id}: $e');
          continue;
        }
      }

      return Right(orders);
    } catch (e) {
      print('Error loading seller orders: $e');
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, OrderModel>> getSellerOrderById({
    required String storeId,
    required String orderId,
  }) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
      }

      final data = doc.data()!;
      
      if (data['seller_id'] != storeId) {
        return Left(ErrorResponse(code: 403, message: 'Pesanan bukan milik toko ini'));
      }

      final orderJson = _prepareOrderJson(doc.id, data);
      return Right(OrderModel.fromJson(orderJson));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> confirmOrder({
    required String storeId,
    required String orderId,
  }) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
      }

      final data = doc.data()!;
      if (data['seller_id'] != storeId) {
        return Left(ErrorResponse(code: 403, message: 'Pesanan bukan milik toko ini'));
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': 'packing',
        'updated_at': FieldValue.serverTimestamp(),
      });

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> shipOrder({
    required String storeId,
    required String orderId,
    required String trackingNumber,
  }) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'shipped',
        'tracking_number': trackingNumber,
        'updated_at': FieldValue.serverTimestamp(),
      });
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> cancelOrderBySeller({
    required String storeId,
    required String orderId,
    required String reason,
  }) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Pesanan tidak ditemukan'));
      }

      final data = doc.data()!;
      if (data['seller_id'] != storeId) {
        return Left(ErrorResponse(code: 403, message: 'Pesanan bukan milik toko ini'));
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'cancellation_reason': reason,
        'cancelled_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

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

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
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
