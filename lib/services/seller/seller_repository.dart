import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../lib/model/error_response.dart';
import 'seller_data_source.dart';
import 'model/seller_verification_model.dart';
import 'model/store_model.dart';
import 'model/add_product_model.dart';
import 'model/store_shipping_setting_model.dart';

class SellerRepository {
  final SellerDataSource _dataSource;

  SellerRepository(this._dataSource);

  Future<Either<ErrorResponse, SellerVerificationModel>> submitVerification({
    required String userId,
    required String businessType,
    required String ktpImageUrl,
    required String fullName,
    required String nik,
    required bool agreedToTerms,
  }) async {
    return await _dataSource.submitVerification(
      userId: userId,
      businessType: businessType,
      ktpImageUrl: ktpImageUrl,
      fullName: fullName,
      nik: nik,
      agreedToTerms: agreedToTerms,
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
  }) async {
    return await _dataSource.addProduct(
      storeId: storeId,
      productName: productName,
      description: description,
      price: price,
      stock: stock,
      category: category,
      imageUrls: imageUrls,
    );
  }

  Future<Either<ErrorResponse, List<AddProductModel>>> getStoreProducts(String storeId) async {
    return await _dataSource.getStoreProducts(storeId);
  }

  Future<Either<ErrorResponse, String>> uploadImage(XFile imageFile) async {
    return await _dataSource.uploadImage(imageFile);
  }
}
