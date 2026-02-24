import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/review_model.dart';
import 'review_data_source.dart';

class ReviewRepository {
  final ReviewDataSource _dataSource;

  ReviewRepository(this._dataSource);

  Future<Either<ErrorResponse, ReviewModel>> createReview({
    required String orderId,
    required ReviewBookInfo bookInfo,
    required int rating,
    required String review,
    required String userName,
  }) {
    return _dataSource.createReview(
      orderId: orderId,
      bookInfo: bookInfo,
      rating: rating,
      review: review,
      userName: userName,
    );
  }

  Future<Either<ErrorResponse, ReviewModel?>> getReviewByOrderId(
      String orderId) {
    return _dataSource.getReviewByOrderId(orderId);
  }

  Future<Either<ErrorResponse, List<ReviewModel>>> getReviewsByStoreId(
      String storeId) {
    return _dataSource.getReviewsByStoreId(storeId);
  }

  Future<Either<ErrorResponse, ReviewModel>> replyToReview({
    required String reviewId,
    required String reply,
  }) {
    return _dataSource.replyToReview(
      reviewId: reviewId,
      reply: reply,
    );
  }

  Future<Either<ErrorResponse, int>> getUnrepliedReviewCount(String storeId) {
    return _dataSource.getUnrepliedReviewCount(storeId);
  }
}
