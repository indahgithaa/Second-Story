import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/book/model/book_image_model.dart';
import 'package:second_story/services/shared/book/model/book_approval_status.dart';

enum ProductStatus {
  active('Aktif'),
  underReview('Sedang Diperiksa'),
  archived('Diarsipkan'),
  rejected('Ditolak'),
  ordered('Dipesan'),
  sold('Terjual');

  final String label;
  const ProductStatus(this.label);
}

class SellerProductModel {
  final BookModel book;
  final int stock;
  final int soldCount;
  final int favoriteCount;
  final ProductStatus productStatus;

  SellerProductModel({
    required this.book,
    required this.stock,
    this.soldCount = 0,
    this.favoriteCount = 0,
    required this.productStatus,
  });

  factory SellerProductModel.fromJson(Map<String, dynamic> json) {
    return SellerProductModel(
      book: BookModel.fromJson(json['book'] as Map<String, dynamic>),
      stock: json['stock'] as int,
      soldCount: json['sold_count'] as int? ?? 0,
      favoriteCount: json['favorite_count'] as int? ?? 0,
      productStatus: _getProductStatus(
        json['stock'] as int,
        json['is_active'] as bool? ?? true,
        json['approval_status'] as String?,
        json['is_archived'] as bool? ?? false,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book': book.toJson(),
      'stock': stock,
      'sold_count': soldCount,
      'favorite_count': favoriteCount,
      'product_status': productStatus.label,
    };
  }

  static ProductStatus _getProductStatus(int stock, bool isActive, String? approvalStatus, bool isArchived) {
    if (isArchived) {
      return ProductStatus.archived;
    }
    if (approvalStatus == 'rejected') {
      return ProductStatus.rejected;
    }
    if (approvalStatus == 'pending') {
      return ProductStatus.underReview;
    }
    if (approvalStatus == 'approved' && isActive) {
      return ProductStatus.active;
    }
    if (!isActive) {
      return ProductStatus.archived;
    }
    return ProductStatus.active;
  }


  String get id => book.id;
  String get title => book.title;
  String get author => book.author;
  double get price => book.price;
  String? get coverImageUrl => book.coverImageUrl;
  int get viewsCount => book.viewsCount;
  bool get isActive => book.isActive;
  String get conditionLevel => book.conditionLevel;
  BookApprovalStatus get approvalStatus => book.approvalStatus;
  String? get description => book.description;
  String? get genre => book.genre;
  double? get weight => book.weight;
  String? get bookType => book.bookType;
  List<BookImageModel>? get images => book.images;
}
