import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/seller/products/model/seller_product_model.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/book/model/book_image_model.dart';
import 'package:second_story/services/shared/book/model/book_approval_status.dart';

class SellerProductDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  Future<Either<ErrorResponse, List<SellerProductModel>>> getSellerProducts({
    required String storeId,
    ProductStatus? status,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('books')
          .where('store_id', isEqualTo: storeId)
          .get();

      List<SellerProductModel> products = [];

      for (var doc in querySnapshot.docs) {
        try {
          final data = doc.data();

          List<BookImageModel>? images;
          String? coverImageUrl;

          if (data['images'] != null && data['images'] is List) {
            final imageList = data['images'] as List;
            if (imageList.isNotEmpty) {
              images = imageList.asMap().entries.map((entry) {
                return BookImageModel(
                  id: '${doc.id}_img_${entry.key}',
                  bookId: doc.id,
                  imageUrl: entry.value as String,
                  imageType: entry.key == 0 ? 'front_cover' : 'other',
                  orderPosition: entry.key,
                  createdAt: DateTime.now(),
                );
              }).toList();
              coverImageUrl = imageList[0] as String;
            }
          }

          final approvalStatus = data['approval_status'] as String? ?? 'pending';
          final isArchived = data['is_archived'] as bool? ?? false;
          final isActive = data['is_active'] as bool? ?? (approvalStatus == 'approved');

          final book = BookModel(
            id: doc.id,
            sellerId: storeId,
            title: data['product_name'] as String? ?? data['title'] as String? ?? 'Untitled',
            author: data['author'] as String? ?? 'Unknown',
            description: data['description'] as String?,
            price: (data['price'] as num?)?.toDouble() ?? 0.0,
            conditionLevel: data['condition_level'] as String? ?? 'C',
            genre: data['category'] as String? ?? data['genre'] as String?,
            status: data['status'] as String? ?? 'Available',
            isActive: isActive,
            viewsCount: data['views_count'] as int? ?? 0,
            createdAt: _parseDate(data['created_at']),
            updatedAt: _parseDate(data['updated_at'] ?? data['created_at']),
            coverImageUrl: coverImageUrl,
            images: images,
            notes: data['notes'] as String?,
            weight: (data['weight'] as num?)?.toDouble(),
            pages: (data['pages'] as num?)?.toInt(),
            bookType: data['book_type'] as String?,
            isOrdered: data['is_ordered'] as bool? ?? false,
            orderedBy: data['ordered_by'] as String?,
            approvalStatus: BookApprovalStatus.fromString(approvalStatus),
            rejectionReason: data['rejection_reason'] as String?,
            reviewedAt: data['reviewed_at'] != null ? _parseDate(data['reviewed_at']) : null,
          );

          ProductStatus productStatus;
          final isOrdered = data['is_ordered'] as bool? ?? false;
          final orderStatus = data['order_status'] as String?;
          if (isArchived) {
            productStatus = ProductStatus.archived;
          } else if (approvalStatus == 'pending') {
            productStatus = ProductStatus.underReview;
          } else if (approvalStatus == 'rejected') {
            productStatus = ProductStatus.rejected;
          } else if (isOrdered && (orderStatus == 'shipped' || orderStatus == 'completed')) {
            productStatus = ProductStatus.sold;
          } else if (isOrdered) {
            productStatus = ProductStatus.ordered;
          } else if (approvalStatus == 'approved') {
            productStatus = ProductStatus.active;
          } else {
            productStatus = ProductStatus.archived;
          }

          final product = SellerProductModel(
            book: book,
            stock: data['stock'] as int? ?? 1,
            soldCount: data['sold_count'] as int? ?? 0,
            favoriteCount: data['favorite_count'] as int? ?? 0,
            productStatus: productStatus,
          );

          if (status == null || product.productStatus == status) {
            products.add(product);
          }
        } catch (e) {
          print('Error parsing product ${doc.id}: $e');
          continue;
        }
      }

      products.sort((a, b) => b.book.createdAt.compareTo(a.book.createdAt));

      return Right(products);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, SellerProductModel>> getSellerProductById({
    required String storeId,
    required String productId,
  }) async {
    try {
      final doc = await _firestore.collection('books').doc(productId).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Produk tidak ditemukan'));
      }

      final data = doc.data()!;

      if (data['store_id'] != storeId) {
        return Left(ErrorResponse(code: 403, message: 'Produk bukan milik toko ini'));
      }

      List<BookImageModel>? images;
      String? coverImageUrl;

      if (data['images'] != null && data['images'] is List) {
        final imageList = data['images'] as List;
        if (imageList.isNotEmpty) {
          images = imageList.asMap().entries.map((entry) {
            return BookImageModel(
              id: '${doc.id}_img_${entry.key}',
              bookId: doc.id,
              imageUrl: entry.value as String,
              imageType: entry.key == 0 ? 'front_cover' : 'other',
              orderPosition: entry.key,
              createdAt: DateTime.now(),
            );
          }).toList();
          coverImageUrl = imageList[0] as String;
        }
      }

      final approvalStatus = data['approval_status'] as String? ?? 'pending';
      final isArchived = data['is_archived'] as bool? ?? false;

      final book = BookModel(
        id: doc.id,
        sellerId: storeId,
        title: data['product_name'] as String? ?? data['title'] as String? ?? 'Untitled',
        author: data['author'] as String? ?? 'Unknown',
        description: data['description'] as String?,
        price: (data['price'] as num?)?.toDouble() ?? 0.0,
        conditionLevel: data['condition_level'] as String? ?? 'C',
        genre: data['category'] as String? ?? data['genre'] as String?,
        status: data['status'] as String? ?? 'Available',
        isActive: data['is_active'] as bool? ?? (approvalStatus == 'approved'),
        viewsCount: data['views_count'] as int? ?? 0,
        createdAt: _parseDate(data['created_at']),
        updatedAt: _parseDate(data['updated_at'] ?? data['created_at']),
        coverImageUrl: coverImageUrl,
        images: images,
        notes: data['notes'] as String?,
        weight: (data['weight'] as num?)?.toDouble(),
        pages: (data['pages'] as num?)?.toInt(),
        bookType: data['book_type'] as String?,
        approvalStatus: BookApprovalStatus.fromString(approvalStatus),
        rejectionReason: data['rejection_reason'] as String?,
        reviewedAt: data['reviewed_at'] != null ? _parseDate(data['reviewed_at']) : null,
      );

      ProductStatus productStatus;
      final isOrderedById = data['is_ordered'] as bool? ?? false;
      final orderStatusById = data['order_status'] as String?;
      if (isArchived) {
        productStatus = ProductStatus.archived;
      } else if (approvalStatus == 'pending') {
        productStatus = ProductStatus.underReview;
      } else if (approvalStatus == 'rejected') {
        productStatus = ProductStatus.rejected;
      } else if (isOrderedById && (orderStatusById == 'shipped' || orderStatusById == 'completed')) {
        productStatus = ProductStatus.sold;
      } else if (isOrderedById) {
        productStatus = ProductStatus.ordered;
      } else if (approvalStatus == 'approved') {
        productStatus = ProductStatus.active;
      } else {
        productStatus = ProductStatus.archived;
      }

      return Right(SellerProductModel(
        book: book,
        stock: data['stock'] as int? ?? 1,
        soldCount: data['sold_count'] as int? ?? 0,
        favoriteCount: data['favorite_count'] as int? ?? 0,
        productStatus: productStatus,
      ));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> archiveProduct({
    required String storeId,
    required String productId,
  }) async {
    try {
      final doc = await _firestore.collection('books').doc(productId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Produk tidak ditemukan'));
      }

      await _firestore.collection('books').doc(productId).update({
        'is_archived': true,
        'is_active': false,
        'updated_at': DateTime.now().toIso8601String(),
      });

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> deleteProduct({
    required String storeId,
    required String productId,
  }) async {
    try {
      final doc = await _firestore.collection('books').doc(productId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Produk tidak ditemukan'));
      }

      await _firestore.collection('books').doc(productId).delete();

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> updateProduct({
    required String productId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final doc = await _firestore.collection('books').doc(productId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Produk tidak ditemukan'));
      }

      data['updated_at'] = DateTime.now().toIso8601String();
      await _firestore.collection('books').doc(productId).update(data);

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> updateProductStock({
    required String storeId,
    required String productId,
    required int newStock,
  }) async {
    try {
      await _firestore.collection('books').doc(productId).update({
        'stock': newStock,
        'updated_at': DateTime.now().toIso8601String(),
      });

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> toggleProductStatus({
    required String storeId,
    required String productId,
    required bool isActive,
  }) async {
    try {
      await _firestore.collection('books').doc(productId).update({
        'is_active': isActive,
        'updated_at': DateTime.now().toIso8601String(),
      });

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, bool>> unarchiveProduct({
    required String storeId,
    required String productId,
    bool resubmitForReview = false,
  }) async {
    try {
      final doc = await _firestore.collection('books').doc(productId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Produk tidak ditemukan'));
      }

      final data = doc.data()!;
      final approvalStatus = data['approval_status'] as String? ?? 'pending';

      final Map<String, dynamic> updateData = {
        'is_archived': false,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (resubmitForReview) {
        updateData['approval_status'] = 'pending';
        updateData['is_active'] = false;
        updateData['rejection_reason'] = FieldValue.delete();
        updateData['reviewed_at'] = FieldValue.delete();
        updateData['reviewed_by_admin_id'] = FieldValue.delete();
      } else if (approvalStatus == 'approved') {
        updateData['is_active'] = true;
      } else {
        updateData['is_active'] = false;
      }

      await _firestore.collection('books').doc(productId).update(updateData);

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
