import 'package:dartz/dartz.dart';
import '../lib/model/error_response.dart';
import 'model/book_model.dart';
import 'model/carousel_model.dart';

class HomeDataSource {
  // dummy data carousel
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
        author: 'Dwi Cahaya',
        description: 'Sebuah novel tentang perjalanan hidup dan perjuangan seseorang.',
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
          trustScore: 4.8,
          totalTransactions: 45,
        ),
      ),
      BookModel(
        id: '2',
        sellerId: 'seller2',
        title: 'Petualangan Si Kancil',
        author: 'Bambang Susilo',
        description: 'Cerita klasik anak-anak yang menghibur.',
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
        ),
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

  List<String> getGenres() {
    return ['Fantasy', 'History', 'Horror', 'Humor'];
  }
}
