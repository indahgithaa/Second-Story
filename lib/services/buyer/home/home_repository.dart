import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'home_data_source.dart';
import 'model/carousel_model.dart';

class HomeRepository {
  final HomeDataSource _dataSource;

  HomeRepository(this._dataSource);

  Future<Either<ErrorResponse, List<CarouselModel>>> getCarousels() async {
    return await _dataSource.getCarousels();
  }

  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    return await _dataSource.getBooks(genre: genre);
  }

  List<String> getGenres() {
    return _dataSource.getGenres();
  }
}
