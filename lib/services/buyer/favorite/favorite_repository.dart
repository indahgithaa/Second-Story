import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'favorite_data_source.dart';

class FavoriteRepository {
  final FavoriteDataSource _dataSource;

  FavoriteRepository(this._dataSource);

  Future<Either<ErrorResponse, bool>> isFavorite(String bookId) async {
    return await _dataSource.isFavorite(bookId);
  }

  Future<Either<ErrorResponse, void>> addFavorite(String bookId) async {
    return await _dataSource.addFavorite(bookId);
  }

  Future<Either<ErrorResponse, void>> removeFavorite(String bookId) async {
    return await _dataSource.removeFavorite(bookId);
  }

  Future<Either<ErrorResponse, List<BookModel>>> getFavoriteBooks() async {
    return await _dataSource.getFavoriteBooks();
  }
}
