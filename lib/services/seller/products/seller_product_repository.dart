import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/seller/products/model/seller_product_model.dart';
import 'seller_product_data_source.dart';

class SellerProductRepository {
  final SellerProductDataSource _dataSource;

  SellerProductRepository(this._dataSource);

  Future<Either<ErrorResponse, List<SellerProductModel>>> getSellerProducts({
    required String storeId,
    ProductStatus? status,
  }) async {
    return await _dataSource.getSellerProducts(
      storeId: storeId,
      status: status,
    );
  }

  Future<Either<ErrorResponse, SellerProductModel>> getSellerProductById({
    required String storeId,
    required String productId,
  }) async {
    return await _dataSource.getSellerProductById(
      storeId: storeId,
      productId: productId,
    );
  }

  Future<Either<ErrorResponse, bool>> archiveProduct({
    required String storeId,
    required String productId,
  }) async {
    return await _dataSource.archiveProduct(
      storeId: storeId,
      productId: productId,
    );
  }

  Future<Either<ErrorResponse, bool>> deleteProduct({
    required String storeId,
    required String productId,
  }) async {
    return await _dataSource.deleteProduct(
      storeId: storeId,
      productId: productId,
    );
  }

  Future<Either<ErrorResponse, bool>> updateProduct({
    required String productId,
    required Map<String, dynamic> data,
  }) async {
    return await _dataSource.updateProduct(
      productId: productId,
      data: data,
    );
  }

  Future<Either<ErrorResponse, bool>> updateProductStock({
    required String storeId,
    required String productId,
    required int newStock,
  }) async {
    return await _dataSource.updateProductStock(
      storeId: storeId,
      productId: productId,
      newStock: newStock,
    );
  }

  Future<Either<ErrorResponse, bool>> toggleProductStatus({
    required String storeId,
    required String productId,
    required bool isActive,
  }) async {
    return await _dataSource.toggleProductStatus(
      storeId: storeId,
      productId: productId,
      isActive: isActive,
    );
  }

  Future<Either<ErrorResponse, bool>> unarchiveProduct({
    required String storeId,
    required String productId,
    bool resubmitForReview = false,
  }) async {
    return await _dataSource.unarchiveProduct(
      storeId: storeId,
      productId: productId,
      resubmitForReview: resubmitForReview,
    );
  }
}
