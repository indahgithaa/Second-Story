import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/shared/book/book_repository.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'model/carousel_model.dart';

class HomeDataSource {
  final BookRepository _bookRepository;

  HomeDataSource(this._bookRepository);

  Future<Either<ErrorResponse, List<CarouselModel>>> getCarousels() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final carousels = [
        CarouselModel(
          id: '1',
          imageUrl: 'https://via.placeholder.com/600x300/5F7BFF/FFFFFF?text=Pengguna+Baru',
          redirectLink: '/promo',
          displayOrder: 1,
          isActive: true,
        ),
        CarouselModel(
          id: '2',
          imageUrl: 'https://via.placeholder.com/600x300/FF6B6B/FFFFFF?text=Promo+50%25',
          redirectLink: '/books',
          displayOrder: 2,
          isActive: true,
        ),
        CarouselModel(
          id: '3',
          imageUrl: 'https://via.placeholder.com/600x300/4ECDC4/FFFFFF?text=Koleksi+Terbaru',
          redirectLink: '/books/new',
          displayOrder: 3,
          isActive: true,
        ),
      ];

      return Right(carousels);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    return await _bookRepository.getBooks(genre: genre);
  }

  List<String> getGenres() {
    return _bookRepository.getGenres();
  }
}
