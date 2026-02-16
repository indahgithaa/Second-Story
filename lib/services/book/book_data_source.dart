import 'package:dartz/dartz.dart';
import '../lib/model/error_response.dart';
import 'model/book_model.dart';
import 'model/book_image_model.dart';
import 'model/book_condition_model.dart';

class BookDataSource {
  // dummy data buku
  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final now = DateTime.now();
      
      final allBooks = [
        BookModel(
          id: '1',
          sellerId: 'seller1',
          title: 'Ikhlas Penuh Luka',
          author: 'Boy Candra',
          description: null,
          price: 20000,
          conditionLevel: 'A',
          genre: 'Fantasy',
          status: 'Available',
          isActive: true,
          viewsCount: 150,
          createdAt: now.subtract(const Duration(days: 10)),
          updatedAt: now.subtract(const Duration(days: 1)),
          coverImageUrl: 'https://via.placeholder.com/300x400/FFB6C1/000000?text=Ikhlas+Penuh+Luka',
          sellerInfo: SellerInfo(
            id: 'seller1',
            fullname: 'Ayu Maharani',
            location: 'Kota Malang, Jawa Timur',
            trustScore: 4.9,
            totalTransactions: 45,
            sellerVerificationLevel: 2, // Trusted Seller
          ),
          images: [
            BookImageModel(
              id: 'img1_1',
              bookId: '1',
              imageUrl: 'https://via.placeholder.com/600x800/FFB6C1/000000?text=Ikhlas+Penuh+Luka+Cover',
              imageType: 'front_cover',
              orderPosition: 0,
              createdAt: now.subtract(const Duration(days: 10)),
            ),
            BookImageModel(
              id: 'img1_2',
              bookId: '1',
              imageUrl: 'https://via.placeholder.com/600x800/FFD6E1/000000?text=Back+Cover',
              imageType: 'back_cover',
              orderPosition: 1,
              createdAt: now.subtract(const Duration(days: 10)),
            ),
            BookImageModel(
              id: 'img1_3',
              bookId: '1',
              imageUrl: 'https://via.placeholder.com/600x800/FFE6F1/000000?text=Inside+Pages',
              imageType: 'inside_pages',
              orderPosition: 2,
              createdAt: now.subtract(const Duration(days: 10)),
            ),
          ],
          conditionDetail: BookConditionModel(
            id: 'cond_1',
            bookId: '1',
            coverCondition: 'excellent',
            pagesCondition: 'excellent',
            bindingCondition: 'good',
            hasDamage: false,
            damageDescription: null,
            createdAt: now.subtract(const Duration(days: 10)),
          ),
          notes: 'Novel kondisi baru, dibeli 1 bulan yang lalu\nBonus sampul plastik\nDisertai dengan pembatas buku eksklusif',
        ),
        BookModel(
          id: '2',
          sellerId: 'seller2',
          title: 'Petualangan Si Kancil',
          author: 'Bambang Susilo',
          description: null,
          price: 15000,
          conditionLevel: 'B',
          genre: 'Fantasy',
          status: 'Available',
          isActive: true,
          viewsCount: 89,
          createdAt: now.subtract(const Duration(days: 5)),
          updatedAt: now.subtract(const Duration(days: 2)),
          coverImageUrl: 'https://via.placeholder.com/300x400/98D8C8/000000?text=Petualangan+Kancil',
          sellerInfo: SellerInfo(
            id: 'seller2',
            fullname: 'Budi Santoso',
            location: 'Jakarta Selatan',
            trustScore: 4.5,
            totalTransactions: 32,
            sellerVerificationLevel: 1, // Verified
          ),
          images: [
            BookImageModel(
              id: 'img2_1',
              bookId: '2',
              imageUrl: 'https://via.placeholder.com/600x800/98D8C8/000000?text=Petualangan+Kancil',
              imageType: 'front_cover',
              orderPosition: 0,
              createdAt: now.subtract(const Duration(days: 5)),
            ),
            BookImageModel(
              id: 'img2_2',
              bookId: '2',
              imageUrl: 'https://via.placeholder.com/600x800/B8E8D8/000000?text=Back',
              imageType: 'back_cover',
              orderPosition: 1,
              createdAt: now.subtract(const Duration(days: 5)),
            ),
          ],
          conditionDetail: BookConditionModel(
            id: 'cond_2',
            bookId: '2',
            coverCondition: 'good',
            pagesCondition: 'good',
            bindingCondition: 'good',
            hasDamage: false,
            damageDescription: null,
            createdAt: now.subtract(const Duration(days: 5)),
          ),
          notes: 'Buku bekas pakai, masih layak baca\nHalaman lengkap tidak ada yang sobek',
        ),
        BookModel(
          id: '3',
          sellerId: 'seller3',
          title: 'Sejarah Indonesia',
          author: 'Prof. Sartono',
          description: 'Buku sejarah lengkap tentang Indonesia.',
          price: 35000,
          conditionLevel: 'A',
          genre: 'History',
          status: 'Available',
          isActive: true,
          viewsCount: 234,
          createdAt: now.subtract(const Duration(days: 15)),
          updatedAt: now.subtract(const Duration(days: 3)),
          coverImageUrl: 'https://via.placeholder.com/300x400/F7DC6F/000000?text=Sejarah+Indonesia',
          sellerInfo: SellerInfo(
            id: 'seller3',
            fullname: 'Siti Nurhaliza',
            location: 'Bandung, Jawa Barat',
            trustScore: 5.0,
            totalTransactions: 78,
          ),
        ),
        BookModel(
          id: '4',
          sellerId: 'seller1',
          title: 'Misteri Rumah Tua',
          author: 'Rini Anggraini',
          description: 'Novel horor yang menegangkan.',
          price: 25000,
          conditionLevel: 'A',
          genre: 'Horror',
          status: 'Available',
          isActive: true,
          viewsCount: 178,
          createdAt: now.subtract(const Duration(days: 7)),
          updatedAt: now.subtract(const Duration(days: 1)),
          coverImageUrl: 'https://via.placeholder.com/300x400/5D6D7E/FFFFFF?text=Misteri+Rumah+Tua',
          sellerInfo: SellerInfo(
            id: 'seller1',
            fullname: 'Ayu Maharani',
            location: 'Kota Malang, Jawa Timur',
            trustScore: 4.8,
            totalTransactions: 45,
          ),
        ),
        BookModel(
          id: '5',
          sellerId: 'seller4',
          title: 'Komedi Kocak Hari Ini',
          author: 'Joko Widodo',
          description: 'Kumpulan cerita lucu yang menghibur.',
          price: 18000,
          conditionLevel: 'B',
          genre: 'Humor',
          status: 'Available',
          isActive: true,
          viewsCount: 92,
          createdAt: now.subtract(const Duration(days: 12)),
          updatedAt: now.subtract(const Duration(days: 5)),
          coverImageUrl: 'https://via.placeholder.com/300x400/FAD02C/000000?text=Komedi+Kocak',
          sellerInfo: SellerInfo(
            id: 'seller4',
            fullname: 'Dedi Kurniawan',
            location: 'Surabaya, Jawa Timur',
            trustScore: 4.2,
            totalTransactions: 23,
          ),
        ),
        BookModel(
          id: '6',
          sellerId: 'seller2',
          title: 'Dunia Fantasi Ajaib',
          author: 'Maya Putri',
          description: 'Petualangan di dunia fantasi yang menakjubkan.',
          price: 22000,
          conditionLevel: 'A',
          genre: 'Fantasy',
          status: 'Available',
          isActive: true,
          viewsCount: 145,
          createdAt: now.subtract(const Duration(days: 8)),
          updatedAt: now.subtract(const Duration(days: 2)),
          coverImageUrl: 'https://via.placeholder.com/300x400/BB8FCE/FFFFFF?text=Dunia+Fantasi',
          sellerInfo: SellerInfo(
            id: 'seller2',
            fullname: 'Budi Santoso',
            location: 'Jakarta Selatan',
            trustScore: 4.5,
            totalTransactions: 32,
          ),
        ),
        BookModel(
          id: '7',
          sellerId: 'seller5',
          title: 'Perang Dunia II',
          author: 'Dr. Haryanto',
          description: 'Dokumentasi lengkap tentang Perang Dunia II.',
          price: 40000,
          conditionLevel: 'C',
          genre: 'History',
          status: 'Available',
          isActive: true,
          viewsCount: 267,
          createdAt: now.subtract(const Duration(days: 20)),
          updatedAt: now.subtract(const Duration(days: 4)),
          coverImageUrl: 'https://via.placeholder.com/300x400/839192/FFFFFF?text=Perang+Dunia+II',
          sellerInfo: SellerInfo(
            id: 'seller5',
            fullname: 'Agus Prasetyo',
            location: 'Yogyakarta',
            trustScore: 4.7,
            totalTransactions: 56,
          ),
        ),
        BookModel(
          id: '8',
          sellerId: 'seller3',
          title: 'Hantu Sekolah',
          author: 'Annisa Rahma',
          description: 'Cerita seram tentang hantu di sekolah.',
          price: 16000,
          conditionLevel: 'B',
          genre: 'Horror',
          status: 'Available',
          isActive: true,
          viewsCount: 198,
          createdAt: now.subtract(const Duration(days: 6)),
          updatedAt: now.subtract(const Duration(days: 1)),
          coverImageUrl: 'https://via.placeholder.com/300x400/2C3E50/FFFFFF?text=Hantu+Sekolah',
          sellerInfo: SellerInfo(
            id: 'seller3',
            fullname: 'Siti Nurhaliza',
            location: 'Bandung, Jawa Barat',
            trustScore: 5.0,
            totalTransactions: 78,
          ),
        ),
      ];

      if (genre != null && genre.isNotEmpty) {
        final filtered = allBooks.where((book) => book.genre == genre).toList();
        return Right(filtered);
      }

      return Right(allBooks);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  Future<Either<ErrorResponse, BookModel>> getBookById(String id) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final booksResult = await getBooks();
      return booksResult.fold(
        (error) => Left(error),
        (books) {
          final book = books.firstWhere(
            (b) => b.id == id,
            orElse: () => throw Exception('Book not found'),
          );
          return Right(book);
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 404, message: e.toString()));
    }
  }

  List<String> getGenres() {
    return ['Fantasy', 'History', 'Horror', 'Humor'];
  }
}
