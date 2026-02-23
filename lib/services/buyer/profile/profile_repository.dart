import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'profile_data_source.dart';
import 'model/user_model.dart';

class ProfileRepository {
  final ProfileDataSource _dataSource;

  ProfileRepository(this._dataSource);

  Future<Either<ErrorResponse, UserModel>> getCurrentUser() async {
    return await _dataSource.getCurrentUser();
  }

  Future<Either<ErrorResponse, UserModel>> updateUserProfile({
    String? fullname,
    String? phone,
    String? profileImageUrl,
  }) async {
    return await _dataSource.updateUserProfile(
      fullname: fullname,
      phone: phone,
      profileImageUrl: profileImageUrl,
    );
  }

  Future<Either<ErrorResponse, double>> getUserBalance() async {
    return await _dataSource.getUserBalance();
  }

  Future<Either<ErrorResponse, int>> getFavoriteCount() async {
    return await _dataSource.getFavoriteCount();
  }

  Future<Either<ErrorResponse, int>> getReviewsCount() async {
    return await _dataSource.getReviewsCount();
  }
}
