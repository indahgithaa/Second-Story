import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../lib/model/error_response.dart';
import 'model/seller_verification_model.dart';
import 'model/store_model.dart';
import 'model/add_product_model.dart';
import 'model/store_shipping_setting_model.dart';

class SellerDataSource {
  // In-memory cache
  final Map<String, SellerVerificationModel> _verifications = {};
  final Map<String, StoreModel> _stores = {};
  final Map<String, List<AddProductModel>> _storeProducts = {};
  final Map<String, StoreShippingSettingModel> _shippingSettings = {};
  final Map<String, String> _uploadedImages = {};

  Future<Either<ErrorResponse, SellerVerificationModel>> submitVerification({
    required String userId,
    required String businessType,
    required String ktpImageUrl,
    required String fullName,
    required String nik,
    required bool agreedToTerms,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      final verification = SellerVerificationModel(
        id: 'verification_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        businessType: businessType,
        ktpImageUrl: ktpImageUrl,
        fullName: fullName,
        nik: nik,
        agreedToTerms: agreedToTerms,
        verificationStatus: 'pending',
        submittedAt: DateTime.now(),
      );

      _verifications[userId] = verification;

      // Simulate instant approval for demo purposes
      await Future.delayed(const Duration(milliseconds: 500));
      final approvedVerification = verification.copyWith(
        verificationStatus: 'approved',
        verifiedAt: DateTime.now(),
      );
      _verifications[userId] = approvedVerification;

      return Right(approvedVerification);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreModel>> createStore({
    required String userId,
    required String storeName,
    String? email,
    String? phoneNumber,
    required String storeAddressId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1200));

      // Check if verification is approved
      final verification = _verifications[userId];
      if (verification == null || verification.verificationStatus != 'approved') {
        return Left(ErrorResponse(
          code: 403,
          message: 'Verifikasi penjual belum disetujui',
        ));
      }

      // Check if user already has a store
      StoreModel? existingStore;
      try {
        existingStore = _stores.values.firstWhere((store) => store.userId == userId);
      } catch (e) {
        existingStore = null;
      }
      
      if (existingStore != null) {
        // Update existing store instead of creating new one
        final updatedStore = existingStore.copyWith(
          storeName: storeName,
          email: email,
          phoneNumber: phoneNumber,
          storeAddressId: storeAddressId,
          updatedAt: DateTime.now(),
        );
        
        _stores[existingStore.id!] = updatedStore;
        
        return Right(updatedStore);
      }

      final now = DateTime.now();
      final store = StoreModel(
        id: 'store_${now.millisecondsSinceEpoch}',
        userId: userId,
        storeName: storeName,
        email: email,
        phoneNumber: phoneNumber,
        storeAddressId: storeAddressId,
        createdAt: now,
        updatedAt: now,
      );

      _stores[store.id!] = store;
      _storeProducts[store.id!] = [];

      return Right(store);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreModel>> getStore(String storeId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final store = _stores[storeId];
      if (store == null) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      return Right(store);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreModel?>> getStoreByUserId(String userId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      StoreModel? store;
      try {
        store = _stores.values.firstWhere((s) => s.userId == userId);
      } catch (e) {
        store = null;
      }
      
      return Right(store);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<ShippingServiceModel>>> getAvailableShippingServices() async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      // Return 11 shipping services as specified
      final services = [
        ShippingServiceModel(
          id: 'jne_reg',
          name: 'JNE REG',
          description: 'JNE Regular Service',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'jne_yes',
          name: 'JNE YES',
          description: 'JNE Yakin Esok Sampai',
          type: 'regular',
          estimatedDays: 1,
        ),
        ShippingServiceModel(
          id: 'jne_oke',
          name: 'JNE OKE',
          description: 'JNE Ongkos Kirim Ekonomis',
          type: 'regular',
          estimatedDays: 3,
        ),
        ShippingServiceModel(
          id: 'jnt_reg',
          name: 'JNT REG',
          description: 'J&T Regular',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'jnt_cargo',
          name: 'JNT CARGO',
          description: 'J&T Cargo',
          type: 'cargo',
          estimatedDays: 3,
        ),
        ShippingServiceModel(
          id: 'sicepat_reg',
          name: 'SiCepat REG',
          description: 'SiCepat Regular',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'sicepat_best',
          name: 'SiCepat BEST',
          description: 'SiCepat Best',
          type: 'regular',
          estimatedDays: 1,
        ),
        ShippingServiceModel(
          id: 'anteraja_reg',
          name: 'Anteraja REG',
          description: 'Anteraja Regular',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'id_express_reg',
          name: 'ID Express REG',
          description: 'ID Express Regular',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'sap_express_reg',
          name: 'SAP Express REG',
          description: 'SAP Express Regular',
          type: 'regular',
          estimatedDays: 2,
        ),
        ShippingServiceModel(
          id: 'ninja_express_std',
          name: 'Ninja Express STD',
          description: 'Ninja Express Standard',
          type: 'regular',
          estimatedDays: 2,
        ),
      ];

      return Right(services);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<StoreShippingSettingModel>>> getStoreShippingSettings(String storeId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final store = _stores[storeId];
      if (store == null) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      // Get settings for this store
      final settings = _shippingSettings.values
          .where((setting) => setting.storeId == storeId)
          .toList();

      return Right(settings);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreShippingSettingModel>> toggleShippingService({
    required String storeId,
    required String shippingServiceId,
    required bool isEnabled,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      final store = _stores[storeId];
      if (store == null) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      final now = DateTime.now();
      final settingKey = '${storeId}_$shippingServiceId';

      // Check if setting exists
      final existingSetting = _shippingSettings[settingKey];

      final setting = existingSetting?.copyWith(
            isEnabled: isEnabled,
            updatedAt: now,
          ) ??
          StoreShippingSettingModel(
            id: settingKey,
            storeId: storeId,
            shippingServiceId: shippingServiceId,
            isEnabled: isEnabled,
            createdAt: now,
            updatedAt: now,
          );

      _shippingSettings[settingKey] = setting;

      return Right(setting);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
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
    try {
      await Future.delayed(const Duration(milliseconds: 2000));

      // Check if store exists, if not find by any store ID in cache
      var store = _stores[storeId];
      if (store == null) {
        // Try to find any store for debugging
        if (_stores.isEmpty) {
          return Left(ErrorResponse(code: 404, message: 'Belum ada toko. Silakan buat toko terlebih dahulu.'));
        }
        // If storeId is invalid but stores exist, use the first store as fallback
        store = _stores.values.first;
        print('Warning: Using fallback store ${store.id} instead of requested $storeId');
      }

      final now = DateTime.now();
      // Use actual store ID from the found/created store
      final actualStoreId = store.id!;
      
      final product = AddProductModel(
        id: 'product_${now.millisecondsSinceEpoch}',
        storeId: actualStoreId,
        productName: productName,
        description: description,
        price: price,
        stock: stock,
        category: category,
        images: imageUrls,
        createdAt: now,
      );

      if (_storeProducts[actualStoreId] == null) {
        _storeProducts[actualStoreId] = [];
      }
      _storeProducts[actualStoreId]!.add(product);

      return Right(product);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<AddProductModel>>> getStoreProducts(String storeId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final products = _storeProducts[storeId] ?? [];
      return Right(products);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, String>> uploadImage(XFile imageFile) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      // Simulate image upload and return a URL
      final imageUrl = 'https://example.com/images/${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      _uploadedImages[imageFile.path] = imageUrl;

      return Right(imageUrl);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengunggah gambar: ${e.toString()}'));
    }
  }
}
