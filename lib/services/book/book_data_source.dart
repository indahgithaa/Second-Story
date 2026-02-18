import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../lib/model/error_response.dart';
import 'model/book_model.dart';
import 'model/book_image_model.dart';

class BookDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch books from products collection
  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    try {
      Query query = _firestore.collection('products');

      // Filter by genre/category if provided
      if (genre != null && genre.isNotEmpty) {
        query = query.where('category', isEqualTo: genre);
      }

      final querySnapshot = await query.orderBy('created_at', descending: true).get();

      if (querySnapshot.docs.isEmpty) {
        return const Right([]);
      }

      // Convert products to books
      List<BookModel> books = [];
      for (var doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          
          // Get store info for seller data
          String? storeId = data['store_id'];
          SellerInfo? sellerInfo;
          
          if (storeId != null) {
            final storeDoc = await _firestore.collection('stores').doc(storeId).get();
            if (storeDoc.exists) {
              final storeData = storeDoc.data()!;
              sellerInfo = SellerInfo(
                id: storeId,
                fullname: storeData['store_name'] ?? 'Unknown Seller',
                location: 'Indonesia', // TODO: Get from address
                trustScore: (storeData['rating'] as num?)?.toDouble() ?? 0.0,
                totalTransactions: storeData['total_sales'] as int? ?? 0,
                sellerVerificationLevel: _getBadgeVerificationLevel(storeData['badge_level'] as String?),
              );
            }
          }

          // Convert product to book model
          final book = BookModel(
            id: doc.id,
            sellerId: storeId ?? '',
            title: data['product_name'] ?? 'Untitled',
            author: data['author'] ?? 'Unknown Author',
            description: data['description'],
            price: (data['price'] as num?)?.toDouble() ?? 0.0,
            conditionLevel: data['condition_level'] ?? 'C',
            genre: data['category'],
            status: 'Available',
            isActive: true,
            viewsCount: data['views_count'] ?? 0,
            createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
            updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
            coverImageUrl: (data['images'] as List?)?.isNotEmpty == true 
                ? data['images'][0] 
                : null,
            sellerInfo: sellerInfo,
            notes: data['notes'],
          );

          books.add(book);
        } catch (e) {
          print('Error parsing book: $e');
          continue; // Skip this book if there's an error
        }
      }

      return Right(books);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  int _getBadgeVerificationLevel(String? badgeLevel) {
    switch (badgeLevel) {
      case 'trusted':
        return 2;
      case 'verified':
        return 1;
      default:
        return 0;
    }
  }

  Future<Either<ErrorResponse, BookModel>> getBookById(String id) async {
    try {
      final doc = await _firestore.collection('products').doc(id).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Book not found'));
      }

      final data = doc.data()!;
      
      // Get store info for seller data
      String? storeId = data['store_id'];
      SellerInfo? sellerInfo;
      
      if (storeId != null) {
        final storeDoc = await _firestore.collection('stores').doc(storeId).get();
        if (storeDoc.exists) {
          final storeData = storeDoc.data()!;
          sellerInfo = SellerInfo(
            id: storeId,
            fullname: storeData['store_name'] ?? 'Unknown Seller',
            location: 'Indonesia',
            trustScore: (storeData['rating'] as num?)?.toDouble() ?? 0.0,
            totalTransactions: storeData['total_sales'] as int? ?? 0,
            sellerVerificationLevel: _getBadgeVerificationLevel(storeData['badge_level'] as String?),
          );
        }
      }

      // Get images if they exist
      List<BookImageModel>? images;
      if (data['images'] != null && data['images'] is List) {
        images = (data['images'] as List).asMap().entries.map((entry) {
          return BookImageModel(
            id: '${doc.id}_img_${entry.key}',
            bookId: doc.id,
            imageUrl: entry.value as String,
            imageType: entry.key == 0 ? 'front_cover' : 'other',
            orderPosition: entry.key,
            createdAt: DateTime.now(),
          );
        }).toList();
      }

      final book = BookModel(
        id: doc.id,
        sellerId: storeId ?? '',
        title: data['product_name'] ?? 'Untitled',
        author: data['author'] ?? 'Unknown Author',
        description: data['description'],
        price: (data['price'] as num?)?.toDouble() ?? 0.0,
        conditionLevel: data['condition_level'] ?? 'C',
        genre: data['category'],
        status: 'Available',
        isActive: true,
        viewsCount: data['views_count'] ?? 0,
        createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        coverImageUrl: (data['images'] as List?)?.isNotEmpty == true 
            ? data['images'][0] 
            : null,
        sellerInfo: sellerInfo,
        images: images,
        notes: data['notes'],
      );

      return Right(book);
    } catch (e) {
      return Left(ErrorResponse(code: 404, message: e.toString()));
    }
  }

  List<String> getGenres() {
    return [
      'Fiction',
      'Non-Fiction',
      'Fantasy',
      'Romance',
      'Thriller',
      'Science Fiction',
      'Mystery',
      'Biography',
      'History',
      'Self-Help',
      'Business',
      'Children',
      'Horror',
      'Poetry',
      'Young Adult',
    ];
  }
}
