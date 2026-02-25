import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'package:second_story/services/shared/book/book_repository.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'model/carousel_model.dart';

class HomeDataSource {
  final BookRepository _bookRepository;

  HomeDataSource(this._bookRepository);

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

  Future<Either<ErrorResponse, List<CarouselModel>>> getCarousels() async {
    try {
      final now = DateTime.now();
      final query = _firestore
          .collection('home_carousels')
          .where('is_active', isEqualTo: true)
          .orderBy('display_order');

      final snapshot = await query.get();
      final carousels = snapshot.docs.map((doc) {
        final data = doc.data();
        return CarouselModel(
          id: doc.id,
          imageUrl: data['image_url'] as String? ?? '',
          redirectLink: data['redirect_link'] as String? ?? '',
          displayOrder: (data['display_order'] as num?)?.toInt() ?? 0,
          isActive: data['is_active'] as bool? ?? true,
          startDate: data['start_date'] != null
              ? _parseDate(data['start_date'])
              : null,
          endDate: data['end_date'] != null
              ? _parseDate(data['end_date'])
              : null,
        );
      }).where((c) {
        if (!c.isActive) return false;
        if (c.startDate != null && c.startDate!.isAfter(now)) return false;
        if (c.endDate != null && c.endDate!.isBefore(now)) return false;
        return true;
      }).toList();

      return Right(carousels);
    } on FirebaseException catch (e) {
      // Firestore-specific issues (indexes, permissions, etc.)
      debugPrint('Firestore exception in getCarousels: ${e.code} ${e.message}');
      // Return empty list instead of bubbling unknown precondition errors
      return const Right([]);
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
