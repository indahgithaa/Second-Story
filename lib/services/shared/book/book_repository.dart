import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'book_data_source.dart';
import 'model/book_model.dart';

class BookRepository {
  final BookDataSource _dataSource;

  BookRepository(this._dataSource);

  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    return await _dataSource.getBooks(genre: genre);
  }

  Future<Either<ErrorResponse, BookModel>> getBookById(String id) async {
    return await _dataSource.getBookById(id);
  }

  List<String> getGenres() {
    return _dataSource.getGenres();
  }
}
