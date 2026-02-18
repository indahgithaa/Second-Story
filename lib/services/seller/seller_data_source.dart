import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../lib/model/error_response.dart';
import 'model/seller_verification_model.dart';
import 'model/store_model.dart';
import 'model/add_product_model.dart';
import 'model/store_shipping_setting_model.dart';

class SellerDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<Either<ErrorResponse, SellerVerificationModel>> submitVerification({
    required String userId,
    required String businessType,
    required String ktpImageUrl,
    required String fullName,
    required String nik,
    required bool agreedToTerms,
  }) async {
    try {
      final now = DateTime.now();
      
      final verification = SellerVerificationModel(
        userId: userId,
        businessType: businessType,
        ktpImageUrl: ktpImageUrl,
        fullName: fullName,
        nik: nik,
        agreedToTerms: agreedToTerms,
        verificationStatus: 'approved', // Auto-approve for now
        submittedAt: now,
        verifiedAt: now,
      );

      // Save to Firestore
      final docRef = await _firestore
          .collection('seller_verifications')
          .add(verification.toJson());
      
      final savedVerification = verification.copyWith(id: docRef.id);
      
      // Update the document with the ID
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
      // Check if verification exists
      final verificationQuery = await _firestore
          .collection('seller_verifications')
          .where('user_id', isEqualTo: userId)
          .where('verification_status', isEqualTo: 'approved')
          .get();

      if (verificationQuery.docs.isEmpty) {
        return Left(ErrorResponse(
          code: 403,
          message: 'Verifikasi penjual belum disetujui',
        ));
      }

      final existingStoreQuery = await _firestore
          .collection('stores')
          .where('user_id', isEqualTo: userId)
          .get();

      final now = DateTime.now();

      if (existingStoreQuery.docs.isNotEmpty) {
        // Update existing store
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

      // Get user data to determine badge level
      final userDoc = await _firestore.collection('users').doc(userId).get();
      bool emailVerified = false;
      bool phoneVerified = false;
      
      if (userDoc.exists) {
        final userData = userDoc.data();
        emailVerified = userData?['emailVerified'] ?? false;
        phoneVerified = userData?['phoneVerified'] ?? false;
      }

      // Determine badge level and quota based on verification
      String badgeLevel = 'unverified';
      int productListingQuota = 3; // Default for unverified
      
      if (emailVerified && phoneVerified) {
        badgeLevel = 'verified';
        productListingQuota = -1; // Unlimited
      }

      // Create new store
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
      
      // Update the document with the ID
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
      // Return static list of shipping services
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
      // Check if store exists
      final storeDoc = await _firestore.collection('stores').doc(storeId).get();
      if (!storeDoc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      final now = DateTime.now();

      // Check if setting already exists
      final existingQuery = await _firestore
          .collection('store_shipping_settings')
          .where('store_id', isEqualTo: storeId)
          .where('shipping_service_id', isEqualTo: shippingServiceId)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        // Update existing setting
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

      // Create new setting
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
      
      // Update the document with the ID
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
  }) async {
    try {
      // Verify store exists
      final storeDoc = await _firestore.collection('stores').doc(storeId).get();
      if (!storeDoc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Toko tidak ditemukan'));
      }

      // Check product limit
      final storeData = storeDoc.data()!;
      final productListingQuota = storeData['product_listing_quota'] as int?;
      
      if (productListingQuota != null && productListingQuota != -1) {
        // Check current product count
        final productsQuery = await _firestore
            .collection('products')
            .where('store_id', isEqualTo: storeId)
            .get();
        
        if (productsQuery.docs.length >= productListingQuota) {
          return Left(ErrorResponse(
            code: 403,
            message: 'Anda telah mencapai batas maksimal $productListingQuota produk. Verifikasi email dan no. HP untuk menambahkan lebih banyak produk.',
          ));
        }
      }

      final now = DateTime.now();

      final product = AddProductModel(
        storeId: storeId,
        productName: productName,
        description: description,
        price: price,
        stock: stock,
        weight: 0, // Default weight if not provided
        category: category,
        images: imageUrls,
        createdAt: now,
      );

      final docRef = await _firestore.collection('products').add(product.toJson());
      final savedProduct = product.copyWith(id: docRef.id);
      
      // Update the document with the ID
      await docRef.update({'id': docRef.id});

      return Right(savedProduct);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<AddProductModel>>> getStoreProducts(String storeId) async {
    try {
      final query = await _firestore
          .collection('products')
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
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      final storageRef = _storage.ref().child('product_images/$fileName');

      // Upload file
      final uploadTask = await storageRef.putFile(File(imageFile.path));
      
      // Get download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return Right(downloadUrl);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengunggah gambar: ${e.toString()}'));
    }
  }
}
