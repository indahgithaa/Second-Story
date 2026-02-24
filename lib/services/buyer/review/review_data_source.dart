import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/review_model.dart';

class ReviewDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _currentUserId => _auth.currentUser?.uid;

  /// Create a new review for a completed order
  Future<Either<ErrorResponse, ReviewModel>> createReview({
    required String orderId,
    required ReviewBookInfo bookInfo,
    required int rating,
    required String review,
    required String userName,
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      // Check if review already exists for this order
      final existing = await _firestore
          .collection('reviews')
          .where('order_id', isEqualTo: orderId)
          .where('user_id', isEqualTo: userId)
          .get();

      if (existing.docs.isNotEmpty) {
        return Left(ErrorResponse(
          code: 409,
          message: 'Anda sudah memberikan penilaian untuk pesanan ini',
        ));
      }

      final now = DateTime.now();
      final reviewModel = ReviewModel(
        id: '',
        orderId: orderId,
        userId: userId,
        userName: userName,
        bookInfo: bookInfo,
        rating: rating,
        review: review,
        createdAt: now,
      );

      final docRef = await _firestore
          .collection('reviews')
          .add(reviewModel.toFirestore());

      // Update store rating
      await _updateStoreRating(bookInfo.storeId ?? bookInfo.sellerId);

      return Right(reviewModel.copyWith(id: docRef.id));
    } catch (e) {
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal mengirim penilaian: $e',
      ));
    }
  }

  /// Check if a review exists for a specific order
  Future<Either<ErrorResponse, ReviewModel?>> getReviewByOrderId(
      String orderId) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final snapshot = await _firestore
          .collection('reviews')
          .where('order_id', isEqualTo: orderId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return const Right(null);
      }

      final doc = snapshot.docs.first;
      return Right(ReviewModel.fromFirestore(doc.id, doc.data()));
    } catch (e) {
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal memuat penilaian: $e',
      ));
    }
  }

  /// Get all reviews for a store/seller
  Future<Either<ErrorResponse, List<ReviewModel>>> getReviewsByStoreId(
      String storeId) async {
    try {
      // Try by store_id in book_info first
      final snapshot = await _firestore
          .collection('reviews')
          .where('book_info.store_id', isEqualTo: storeId)
          .orderBy('created_at', descending: true)
          .get();

      List<ReviewModel> reviews = snapshot.docs
          .map((doc) => ReviewModel.fromFirestore(doc.id, doc.data()))
          .toList();

      // If empty, try by seller_id in book_info
      if (reviews.isEmpty) {
        final snapshot2 = await _firestore
            .collection('reviews')
            .where('book_info.seller_id', isEqualTo: storeId)
            .orderBy('created_at', descending: true)
            .get();

        reviews = snapshot2.docs
            .map((doc) => ReviewModel.fromFirestore(doc.id, doc.data()))
            .toList();
      }

      return Right(reviews);
    } catch (e) {
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal memuat penilaian toko: $e',
      ));
    }
  }

  /// Seller replies to a review
  Future<Either<ErrorResponse, ReviewModel>> replyToReview({
    required String reviewId,
    required String reply,
  }) async {
    try {
      final now = DateTime.now();

      await _firestore.collection('reviews').doc(reviewId).update({
        'seller_reply': reply,
        'seller_reply_at': Timestamp.fromDate(now),
      });

      final doc = await _firestore.collection('reviews').doc(reviewId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(
          code: 404,
          message: 'Penilaian tidak ditemukan',
        ));
      }

      return Right(ReviewModel.fromFirestore(doc.id, doc.data()!));
    } catch (e) {
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal mengirim balasan: $e',
      ));
    }
  }

  /// Update the average store rating after a new review
  Future<void> _updateStoreRating(String storeId) async {
    try {
      // Get all reviews for this store
      final snapshot = await _firestore
          .collection('reviews')
          .where('book_info.store_id', isEqualTo: storeId)
          .get();

      List<QueryDocumentSnapshot> allDocs = snapshot.docs.toList();

      // Also check by seller_id
      if (allDocs.isEmpty) {
        final snapshot2 = await _firestore
            .collection('reviews')
            .where('book_info.seller_id', isEqualTo: storeId)
            .get();
        allDocs = snapshot2.docs.toList();
      }

      if (allDocs.isEmpty) return;

      double totalRating = 0;
      for (final doc in allDocs) {
        final data = doc.data() as Map<String, dynamic>;
        totalRating += (data['rating'] as num?)?.toDouble() ?? 0;
      }

      final avgRating = totalRating / allDocs.length;

      // Update store document
      await _firestore.collection('stores').doc(storeId).update({
        'rating': double.parse(avgRating.toStringAsFixed(1)),
        'total_reviews': allDocs.length,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating store rating: $e');
    }
  }

  /// Get count of reviews that need seller reply for a given store
  Future<Either<ErrorResponse, int>> getUnrepliedReviewCount(
      String storeId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('book_info.store_id', isEqualTo: storeId)
          .where('seller_reply', isNull: true)
          .get();

      return Right(snapshot.docs.length);
    } catch (e) {
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal memuat jumlah penilaian: $e',
      ));
    }
  }
}
