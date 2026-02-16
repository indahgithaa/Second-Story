import 'package:dartz/dartz.dart';
import '../lib/model/error_response.dart';
import 'model/user_model.dart';

class ProfileDataSource {
  //dummy current user
  Future<Either<ErrorResponse, UserModel>> getCurrentUser() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final now = DateTime.now();
      final user = UserModel(
        id: 'user123',
        fullname: 'Putu Indah Githa Cahyani',
        email: 'indahgitha99@gmail.com',
        phone: '+62 812-3456-7890',
        role: 'buyer',
        sellerVerificationLevel: 0,
        trustScore: 4.5,
        totalTransactions: 12,
        unresolvedComplaints: 0,
        profileCompleted: true,
        emailVerified: true,
        phoneVerified: true,
        createdAt: now.subtract(const Duration(days: 365)),
        updatedAt: now,
        balance: 30000,
        profileImageUrl: null, // Using default avatar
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
      await Future.delayed(const Duration(milliseconds: 800));
      
      final currentUser = await getCurrentUser();
      return currentUser.fold(
        (error) => Left(error),
        (user) {
          final updatedUser = user.copyWith(
            fullname: fullname,
            phone: phone,
            profileImageUrl: profileImageUrl,
            updatedAt: DateTime.now(),
          );
          return Right(updatedUser);
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, double>> getUserBalance() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      return const Right(30000);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, int>> getFavoriteCount() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      return const Right(5);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, int>> getReviewsCount() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      return const Right(3);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
