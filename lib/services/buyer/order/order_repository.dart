import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'order_data_source.dart';
import 'model/order_model.dart';

class OrderRepository {
  final OrderDataSource _dataSource;

  OrderRepository(this._dataSource);

  Future<Either<ErrorResponse, List<OrderModel>>> getOrders({
    String? userId,
    OrderStatus? status,
  }) async {
    return await _dataSource.getOrders(userId: userId, status: status);
  }

  Future<Either<ErrorResponse, OrderModel>> getOrderById(String orderId) async {
    return await _dataSource.getOrderById(orderId);
  }

  Future<Either<ErrorResponse, bool>> cancelOrder(String orderId, {String? reason}) async {
    return await _dataSource.cancelOrder(orderId, reason: reason);
  }

  Future<Either<ErrorResponse, bool>> confirmOrder(String orderId) async {
    return await _dataSource.confirmOrder(orderId);
  }

  Future<Either<ErrorResponse, bool>> confirmReceived(String orderId) async {
    return await _dataSource.confirmReceived(orderId);
  }
}
