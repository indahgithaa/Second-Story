import '../../book/model/book_model.dart';

enum ProductStatus {
  active('Aktif'),
  reserved('Reserved'),
  underReview('Sedang Diperiksa');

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

  static ProductStatus _getProductStatus(int stock, bool isActive) {
    if (!isActive) {
      return ProductStatus.underReview;
    } else if (stock <= 0) {
      return ProductStatus.reserved;
    } else {
      return ProductStatus.active;
    }
  }

  // Convenience getters
  String get id => book.id;
  String get title => book.title;
  String get author => book.author;
  double get price => book.price;
  String? get coverImageUrl => book.coverImageUrl;
  int get viewsCount => book.viewsCount;
  bool get isActive => book.isActive;
}
