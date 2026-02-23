import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'seller_data_source.dart';
import 'package:second_story/services/seller/verification/model/seller_verification_model.dart';
import 'package:second_story/services/seller/profile/model/store_model.dart';
import 'package:second_story/services/seller/products/model/add_product_model.dart';
import 'package:second_story/services/seller/shipping/model/store_shipping_setting_model.dart';

class SellerRepository {
  final SellerDataSource _dataSource;

  SellerRepository(this._dataSource);

  Future<Either<ErrorResponse, SellerVerificationModel>> submitVerification({
    required String userId,
    required String fullName,
    required String birthDate,
    required String email,
    required String phoneNumber,
    String? storeAddressId,
    List<String>? shippingTypes,
  }) async {
    return await _dataSource.submitVerification(
      userId: userId,
      fullName: fullName,
      birthDate: birthDate,
      email: email,
      phoneNumber: phoneNumber,
      storeAddressId: storeAddressId,
      shippingTypes: shippingTypes,
    );
  }

  Future<Either<ErrorResponse, StoreModel>> createStore({
    required String userId,
    required String storeName,
    String? email,
    String? phoneNumber,
    required String storeAddressId,
  }) async {
    return await _dataSource.createStore(
      userId: userId,
      storeName: storeName,
      email: email,
      phoneNumber: phoneNumber,
      storeAddressId: storeAddressId,
    );
  }

  Future<Either<ErrorResponse, StoreModel>> getStore(String storeId) async {
    return await _dataSource.getStore(storeId);
  }

  Future<Either<ErrorResponse, StoreModel?>> getStoreByUserId(String userId) async {
    return await _dataSource.getStoreByUserId(userId);
  }

  Future<Either<ErrorResponse, List<ShippingServiceModel>>> getAvailableShippingServices() async {
    return await _dataSource.getAvailableShippingServices();
  }

  Future<Either<ErrorResponse, List<StoreShippingSettingModel>>> getStoreShippingSettings(String storeId) async {
    return await _dataSource.getStoreShippingSettings(storeId);
  }

  Future<Either<ErrorResponse, StoreShippingSettingModel>> toggleShippingService({
    required String storeId,
    required String shippingServiceId,
    required bool isEnabled,
  }) async {
    return await _dataSource.toggleShippingService(
      storeId: storeId,
      shippingServiceId: shippingServiceId,
      isEnabled: isEnabled,
    );
  }

  Future<Either<ErrorResponse, AddProductModel>> addProduct({
    required String storeId,
    required String productName,
    required String description,
    required double price,
    required int stock,
    required String category,
    required List<String> imageUrls,
    required double weight,
    int? pages,
    String? bookType,
    String? conditionLevel,
    String? author,
  }) async {
    print('[SellerRepository] Calling data source addProduct');
    print('  storeId: $storeId');
    print('  productName: $productName');
    
    final result = await _dataSource.addProduct(
      storeId: storeId,
      productName: productName,
      description: description,
      price: price,
      stock: stock,
      category: category,
      imageUrls: imageUrls,
      weight: weight,
      pages: pages,
      bookType: bookType,
      conditionLevel: conditionLevel,
      author: author,
    );
    
    result.fold(
      (error) => print('Data source returned error: ${error.message}'),
      (product) => print('Data source returned success: ${product.id}'),
    );
    
    return result;
  }

  Future<Either<ErrorResponse, List<AddProductModel>>> getStoreProducts(String storeId) async {
    return await _dataSource.getStoreProducts(storeId);
  }

  Future<Either<ErrorResponse, String>> uploadImage(XFile imageFile) async {
    return await _dataSource.uploadImage(imageFile);
  }

  Future<Either<ErrorResponse, String>> updateImage({
    required String oldImageUrl,
    required XFile newImageFile,
  }) async {
    return await _dataSource.updateImage(
      oldImageUrl: oldImageUrl,
      newImageFile: newImageFile,
    );
  }

  Future<Either<ErrorResponse, bool>> deleteImage(String imageUrl) async {
    return await _dataSource.deleteImage(imageUrl);
  }
}
