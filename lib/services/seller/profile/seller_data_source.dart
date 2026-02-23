import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/shared/storage/supabase_storage_service.dart';
import 'package:second_story/services/seller/verification/model/seller_verification_model.dart';
import 'package:second_story/services/seller/profile/model/store_model.dart';
import 'package:second_story/services/seller/products/model/add_product_model.dart';
import 'package:second_story/services/seller/shipping/model/store_shipping_setting_model.dart';

class SellerDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseStorageService _storageService = SupabaseStorageService();

  Future<Either<ErrorResponse, SellerVerificationModel>> submitVerification({
    required String userId,
    required String fullName,
    required String birthDate,
    required String email,
    required String phoneNumber,
    String? storeAddressId,
    List<String>? shippingTypes,
  }) async {
    try {
      final now = DateTime.now();
      
      final verification = SellerVerificationModel(
        userId: userId,
        fullName: fullName,
        birthDate: birthDate,
        email: email,
        phoneNumber: phoneNumber,
        storeAddressId: storeAddressId ?? '',
        shippingTypes: shippingTypes ?? [],
        verificationStatus: 'approved',
        submittedAt: now,
        verifiedAt: now,
      );

      final docRef = await _firestore
          .collection('seller_verifications')
          .add(verification.toJson());
      
      final savedVerification = verification.copyWith(id: docRef.id);
      
      await docRef.update({'id': docRef.id});

      return Right(savedVerification);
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
      final verificationQuery = await _firestore
          .collection('seller_verifications')
          .where('user_id', isEqualTo: userId)
          .where('verification_status', isEqualTo: 'approved')
          .get();

      if (verificationQuery.docs.isEmpty) {
        return Left(ErrorResponse(
          code: 403,
          message: 'Pendaftaran penjual belum disetujui',
        ));
      }

      final existingStoreQuery = await _firestore
          .collection('stores')
          .where('user_id', isEqualTo: userId)
          .get();

      final now = DateTime.now();

      if (existingStoreQuery.docs.isNotEmpty) {
        final docRef = existingStoreQuery.docs.first.reference;
        final existingStore = StoreModel.fromJson({
          ...existingStoreQuery.docs.first.data(),
          'id': existingStoreQuery.docs.first.id,
        });

        final updatedStore = existingStore.copyWith(
          storeName: storeName,
          email: email,
          phoneNumber: phoneNumber,
          storeAddressId: storeAddressId,
          updatedAt: now,
        );

        await docRef.update(updatedStore.toJson());
        return Right(updatedStore);
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();
      bool emailVerified = false;
      bool phoneVerified = false;
      
      if (userDoc.exists) {
        final userData = userDoc.data();
        emailVerified = userData?['emailVerified'] ?? false;
        phoneVerified = userData?['phoneVerified'] ?? false;
      }

      String badgeLevel = 'unverified';
      int productListingQuota = 3; 
      
      if (emailVerified) {
        badgeLevel = 'verified';
        productListingQuota = -1;
      }

      final store = StoreModel(
        userId: userId,
        storeName: storeName,
        email: email,
        phoneNumber: phoneNumber,
        storeAddressId: storeAddressId,
        badgeLevel: badgeLevel,
        emailVerified: emailVerified,
        phoneVerified: phoneVerified,
        productListingQuota: productListingQuota,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore.collection('stores').add(store.toJson());
      final savedStore = store.copyWith(id: docRef.id);
      
      await docRef.update({'id': docRef.id});

      return Right(savedStore);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreModel>> getStore(String storeId) async {
    try {
      final doc = await _firestore.collection('stores').doc(storeId).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      final store = StoreModel.fromJson({
        ...doc.data()!,
        'id': doc.id,
      });

      return Right(store);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, StoreModel?>> getStoreByUserId(String userId) async {
    try {
      final query = await _firestore
          .collection('stores')
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return const Right(null);
      }

      final store = StoreModel.fromJson({
        ...query.docs.first.data(),
        'id': query.docs.first.id,
      });

      return Right(store);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<ShippingServiceModel>>> getAvailableShippingServices() async {
    try {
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
      final query = await _firestore
          .collection('store_shipping_settings')
          .where('store_id', isEqualTo: storeId)
          .get();

      final settings = query.docs
          .map((doc) => StoreShippingSettingModel.fromJson({
                ...doc.data(),
                'id': doc.id,
              }))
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
      final storeDoc = await _firestore.collection('stores').doc(storeId).get();
      if (!storeDoc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      final now = DateTime.now();

      final existingQuery = await _firestore
          .collection('store_shipping_settings')
          .where('store_id', isEqualTo: storeId)
          .where('shipping_service_id', isEqualTo: shippingServiceId)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        final docRef = existingQuery.docs.first.reference;
        final existingSetting = StoreShippingSettingModel.fromJson({
          ...existingQuery.docs.first.data(),
          'id': existingQuery.docs.first.id,
        });

        final updatedSetting = existingSetting.copyWith(
          isEnabled: isEnabled,
          updatedAt: now,
        );

        await docRef.update(updatedSetting.toJson());
        return Right(updatedSetting);
      }

      final setting = StoreShippingSettingModel(
        storeId: storeId,
        shippingServiceId: shippingServiceId,
        isEnabled: isEnabled,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore
          .collection('store_shipping_settings')
          .add(setting.toJson());

      final savedSetting = setting.copyWith(id: docRef.id);
      
      await docRef.update({'id': docRef.id});

      return Right(savedSetting);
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
    required double weight,
    int? pages,
    String? bookType,
    String? conditionLevel,
    String? author,
  }) async {
    try {
      print('START addProduct - storeId: $storeId');
      print('Product details: $productName, price: $price, ${imageUrls.length} images');
      
      final storeDoc = await _firestore.collection('stores').doc(storeId).get();
      if (!storeDoc.exists) {
        print('Store not found: $storeId');
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }
      print('Store found: $storeId');

      final storeData = storeDoc.data()!;
      final productListingQuota = storeData['product_listing_quota'] as int?;
      print('Product listing quota: $productListingQuota');
      
      if (productListingQuota != null && productListingQuota != -1) {
        final productsQuery = await _firestore
            .collection('books')
            .where('store_id', isEqualTo: storeId)
            .get();
        
        final activeAndPendingCount = productsQuery.docs.where((doc) {
          final data = doc.data();
          final approvalStatus = data['approval_status'] as String?;
          final isArchived = data['is_archived'] as bool? ?? false;
          return !isArchived && (approvalStatus == 'pending' || approvalStatus == 'approved');
        }).length;
        
        print('Active + pending products count: $activeAndPendingCount');
        
        if (activeAndPendingCount >= productListingQuota) {
          print('Quota exceeded');
          return Left(ErrorResponse(
            code: 403,
            message: 'Anda telah mencapai batas maksimal $productListingQuota produk (aktif + pending). Verifikasi email untuk menjadi Verified Seller dan jual buku tanpa batas.',
          ));
        }
      }

      final now = DateTime.now();

      final productData = {
        'store_id': storeId,
        'product_name': productName,
        'description': description,
        'price': price,
        'stock': stock,
        'weight': weight,
        if (pages != null) 'pages': pages,
        'category': category,
        'images': imageUrls,
        'created_at': now.toIso8601String(),
        'approval_status': 'pending',
        if (bookType != null) 'book_type': bookType,
        if (conditionLevel != null) 'condition_level': conditionLevel,
        if (author != null) 'author': author,
      };

      print('Attempting to write to Firestore...');
      print('Data to save: $productData');
      
      final docRef = await _firestore.collection('books').add(productData);
      print('Document created with ID: ${docRef.id}');
      
      final savedProduct = AddProductModel(
        id: docRef.id,
        storeId: storeId,
        productName: productName,
        description: description,
        price: price,
        stock: stock,
        weight: weight,
        pages: pages,
        category: category,
        images: imageUrls,
        createdAt: now,
      );
      
      print('Updating document with ID field...');
      await docRef.update({'id': docRef.id});
      print('Document updated successfully!');
      
      print('Product added successfully: ${docRef.id}');
      return Right(savedProduct);
    } catch (e, stackTrace) {
      print('ERROR in addProduct: $e');
      print('Stack trace: $stackTrace');
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<AddProductModel>>> getStoreProducts(String storeId) async {
    try {
      final query = await _firestore
          .collection('books')
          .where('store_id', isEqualTo: storeId)
          .orderBy('created_at', descending: true)
          .get();

      final products = query.docs
          .map((doc) => AddProductModel.fromJson({
                ...doc.data(),
                'id': doc.id,
              }))
          .toList();

      return Right(products);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, String>> uploadImage(XFile imageFile) async {
    return await _storageService.uploadProductImage(imageFile);
  }

  Future<Either<ErrorResponse, String>> updateImage({
    required String oldImageUrl,
    required XFile newImageFile,
  }) async {
    return await _storageService.updateProductImage(
      oldImageUrl: oldImageUrl,
      newImageFile: newImageFile,
    );
  }

  Future<Either<ErrorResponse, bool>> deleteImage(String imageUrl) async {
    return await _storageService.deleteProductImage(imageUrl);
  }
}
