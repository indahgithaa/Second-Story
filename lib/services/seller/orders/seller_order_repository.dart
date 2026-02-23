import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'seller_order_data_source.dart';

class SellerOrderRepository {
  final SellerOrderDataSource _dataSource;

  SellerOrderRepository(this._dataSource);

  Future<Either<ErrorResponse, List<OrderModel>>> getSellerOrders({
    required String storeId,
    OrderStatus? status,
  }) async {
    return await _dataSource.getSellerOrders(
      storeId: storeId,
      status: status,
    );
  }

  Future<Either<ErrorResponse, OrderModel>> getSellerOrderById({
    required String storeId,
    required String orderId,
  }) async {
    return await _dataSource.getSellerOrderById(
      storeId: storeId,
      orderId: orderId,
    );
  }

  Future<Either<ErrorResponse, bool>> confirmOrder({
    required String storeId,
    required String orderId,
  }) async {
    return await _dataSource.confirmOrder(
      storeId: storeId,
      orderId: orderId,
    );
  }

  Future<Either<ErrorResponse, bool>> shipOrder({
    required String storeId,
    required String orderId,
    required String trackingNumber,
  }) async {
    return await _dataSource.shipOrder(
      storeId: storeId,
      orderId: orderId,
      trackingNumber: trackingNumber,
    );
  }

  Future<Either<ErrorResponse, bool>> cancelOrderBySeller({
    required String storeId,
    required String orderId,
    required String reason,
  }) async {
    return await _dataSource.cancelOrderBySeller(
      storeId: storeId,
      orderId: orderId,
      reason: reason,
    );
  }
}
