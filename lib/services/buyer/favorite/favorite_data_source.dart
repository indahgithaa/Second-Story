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
          .orderBy('createdAt', descending: true)
          .get();

      if (favSnapshot.docs.isEmpty) {
        return const Right([]);
      }

      final bookIds = favSnapshot.docs
          .map((doc) => doc.data()['bookId'] as String)
          .toList();

      final List<BookModel> books = [];

      // Firestore 'whereIn' supports max 10 items per query
      for (var i = 0; i < bookIds.length; i += 10) {
        final chunk = bookIds.sublist(
          i,
          i + 10 > bookIds.length ? bookIds.length : i + 10,
        );

        final booksSnapshot = await _firestore
            .collection('books')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        for (final doc in booksSnapshot.docs) {
          final data = doc.data();
          data['id'] = doc.id;
          books.add(BookModel.fromJson(data));
        }
      }

      return Right(books);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
