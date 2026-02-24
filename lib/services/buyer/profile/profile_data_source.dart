import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/user_model.dart';

class ProfileDataSource {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  ProfileDataSource({
    required firebase_auth.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  Future<Either<ErrorResponse, UserModel>> getCurrentUser() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        return Left(ErrorResponse(code: 404, message: 'User data not found'));
      }

      final data = userDoc.data() as Map<String, dynamic>;
      
      final user = UserModel(
        id: currentUser.uid,
        fullname: data['fullName'] ?? '',
        email: data['email'] ?? currentUser.email ?? '',
        phone: data['phone'],
        role: data['role'] ?? 'buyer',
        sellerVerificationLevel: data['sellerVerificationLevel'] ?? 0,
        trustScore: (data['trustScore'] ?? 0).toDouble(),
        totalTransactions: data['totalTransactions'] ?? 0,
        unresolvedComplaints: data['unresolvedComplaints'] ?? 0,
        profileCompleted: data['profileCompleted'] ?? false,
        emailVerified: currentUser.emailVerified,
        phoneVerified: data['phoneVerified'] ?? false,
        createdAt: data['createdAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
            : DateTime.now(),
        updatedAt: data['updatedAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(data['updatedAt'])
            : DateTime.now(),
        balance: (data['balance'] ?? 0).toDouble(),
        profileImageUrl: data['profileImageUrl'],
      );

      return Right(user);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, UserModel>> updateUserProfile({
    String? fullname,
    String? phone,
    String? profileImageUrl,
  }) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final updates = <String, dynamic>{
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      if (fullname != null) {
        updates['fullName'] = fullname;
        await currentUser.updateDisplayName(fullname);
      }
      if (phone != null) {
        updates['phone'] = phone;
      }
      if (profileImageUrl != null) {
        updates['profileImageUrl'] = profileImageUrl;
      }

      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .update(updates);

      return await getCurrentUser();
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, double>> getUserBalance() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        return Left(ErrorResponse(code: 404, message: 'User data not found'));
      }

      final data = userDoc.data() as Map<String, dynamic>;
      final balance = (data['balance'] ?? 0).toDouble();

      return Right(balance);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, int>> getFavoriteCount() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final countQuery = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: currentUser.uid)
          .count()
          .get();

      return Right(countQuery.count ?? 0);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, int>> getReviewsCount() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        return Left(ErrorResponse(code: 401, message: 'User not authenticated'));
      }

      final countQuery = await _firestore
          .collection('reviews')
          .where('userId', isEqualTo: currentUser.uid)
          .count()
          .get();

      return Right(countQuery.count ?? 0);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
