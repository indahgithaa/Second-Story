import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/book_model.dart';
import 'model/book_image_model.dart';

class BookDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    
    if (value is Timestamp) {
      return value.toDate();
    } else if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  Future<Either<ErrorResponse, List<BookModel>>> getBooks({String? genre}) async {
    try {
      print('Fetching books from Firestore collection: books');
      if (genre != null) print('   Filter by genre: $genre');
      
      Query query = _firestore.collection('books');

      query = query.where('approval_status', isEqualTo: 'approved');

      if (genre != null && genre.isNotEmpty) {
        query = query.where('category', isEqualTo: genre);
      }

      QuerySnapshot querySnapshot;
      try {
        querySnapshot = await query.orderBy('created_at', descending: true).get();
      } catch (e) {
        print('OrderBy failed (missing index?), fetching without order: $e');
        querySnapshot = await query.get();
      }

      print('   Found ${querySnapshot.docs.length} documents');

      if (querySnapshot.docs.isEmpty) {
        print('No books found in collection');
        return const Right([]);
      }

      List<BookModel> books = [];
      for (var doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          
          if (data['is_ordered'] == true) {
            print('   Skipping ordered book: ${doc.id} - ${data['product_name']}');
            continue;
          }
          
          print('   Processing book: ${doc.id} - ${data['product_name']}');
          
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
            createdAt: _parseDate(data['created_at']),
            updatedAt: _parseDate(data['updated_at']),
            coverImageUrl: (data['images'] as List?)?.isNotEmpty == true 
                ? data['images'][0] 
                : null,
            sellerInfo: sellerInfo,
            notes: data['notes'],
            pages: (data['pages'] as num?)?.toInt(),
          );

          books.add(book);
          print('Added: ${book.title} - Rp ${book.price}');
        } catch (e) {
          print('Error parsing book ${doc.id}: $e');
          continue;
        }
      }

      print('Successfully loaded ${books.length} books');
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
      final doc = await _firestore.collection('books').doc(id).get();

      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Book not found'));
      }

      final data = doc.data()!;
      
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
        createdAt: _parseDate(data['created_at']),
        updatedAt: _parseDate(data['updated_at']),
        coverImageUrl: (data['images'] as List?)?.isNotEmpty == true 
            ? data['images'][0] 
            : null,
        sellerInfo: sellerInfo,
        images: images,
        notes: data['notes'],
        pages: (data['pages'] as num?)?.toInt(),
        isOrdered: data['is_ordered'] == true,
        orderedBy: data['ordered_by'] as String?,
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
