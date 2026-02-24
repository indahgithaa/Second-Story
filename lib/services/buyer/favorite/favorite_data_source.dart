import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';

class FavoriteDataSource {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FavoriteDataSource({
    required firebase_auth.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  String? get _currentUserId => _firebaseAuth.currentUser?.uid;

  int _getBadgeVerificationLevel(String? badgeLevel) {
    switch (badgeLevel) {
      case 'trusted':
        return 2;
      case 'verified':
        return 1;
      default:
        return 0;
    }
  }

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

  Future<Either<ErrorResponse, bool>> isFavorite(String bookId) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return const Right(false);
      }

      final doc = await _firestore
          .collection('favorites')
          .doc('${userId}_$bookId')
          .get();

      return Right(doc.exists);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, void>> addFavorite(String bookId) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      await _firestore.collection('favorites').doc('${userId}_$bookId').set({
        'userId': userId,
        'bookId': bookId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return const Right(null);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, void>> removeFavorite(String bookId) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      await _firestore
          .collection('favorites')
          .doc('${userId}_$bookId')
          .delete();

      return const Right(null);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<BookModel>>> getFavoriteBooks() async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final favSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .get();

      if (favSnapshot.docs.isEmpty) {
        return const Right([]);
      }

      final bookIds = favSnapshot.docs
          .map((doc) => doc.data()['bookId'] as String)
          .toList();

      final List<BookModel> books = [];

      for (var i = 0; i < bookIds.length; i += 10) {
        final chunk = bookIds.sublist(
          i,
          i + 10 > bookIds.length ? bookIds.length : i + 10,
        );

        final booksSnapshot = await _firestore
            .collection('books')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        // Batch-fetch all unique stores in parallel (eliminates N+1)
        final storeIds = <String>{};
        for (final doc in booksSnapshot.docs) {
          final storeId = doc.data()['store_id'] as String?;
          if (storeId != null) storeIds.add(storeId);
        }

        final storeMap = <String, Map<String, dynamic>>{};
        if (storeIds.isNotEmpty) {
          final storeFutures = storeIds.map(
            (id) => _firestore.collection('stores').doc(id).get(),
          );
          final storeDocs = await Future.wait(storeFutures);
          for (var storeDoc in storeDocs) {
            if (storeDoc.exists) {
              storeMap[storeDoc.id] = storeDoc.data()!;
            }
          }
        }

        for (final doc in booksSnapshot.docs) {
          final data = doc.data();

          String? storeId = data['store_id'] as String?;
          SellerInfo? sellerInfo;

          if (storeId != null && storeMap.containsKey(storeId)) {
            final storeData = storeMap[storeId]!;
            sellerInfo = SellerInfo(
              id: storeId,
              fullname: storeData['store_name'] ?? 'Unknown Seller',
              location: 'Indonesia',
              trustScore:
                  (storeData['rating'] as num?)?.toDouble() ?? 0.0,
              totalTransactions:
                  storeData['total_sales'] as int? ?? 0,
              sellerVerificationLevel:
                  _getBadgeVerificationLevel(
                      storeData['badge_level'] as String?),
            );
          }

          final book = BookModel(
            id: doc.id,
            sellerId: storeId ?? '',
            title: data['product_name'] ?? 'Untitled',
            author: data['author'] ?? 'Unknown Author',
            description: data['description'] as String?,
            price: (data['price'] as num?)?.toDouble() ?? 0.0,
            conditionLevel: data['condition_level'] as String? ?? 'C',
            genre: data['category'] as String?,
            status: 'Available',
            isActive: true,
            viewsCount: data['views_count'] as int? ?? 0,
            createdAt: _parseDate(data['created_at']),
            updatedAt: _parseDate(data['updated_at']),
            coverImageUrl: (data['images'] as List?)?.isNotEmpty == true
                ? data['images'][0]
                : null,
            sellerInfo: sellerInfo,
            notes: data['notes'] as String?,
            pages: (data['pages'] as num?)?.toInt(),
          );

          books.add(book);
        }
      }

      return Right(books);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
