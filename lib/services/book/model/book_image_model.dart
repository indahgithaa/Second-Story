class BookImageModel {
  final String id;
  final String bookId;
  final String imageUrl;
  final String imageType; // front_cover, back_cover, inside_pages, damage
  final int orderPosition;
  final DateTime createdAt;

  BookImageModel({
    required this.id,
    required this.bookId,
    required this.imageUrl,
    required this.imageType,
    required this.orderPosition,
    required this.createdAt,
  });

  factory BookImageModel.fromJson(Map<String, dynamic> json) {
    return BookImageModel(
      id: json['id'] as String,
      bookId: json['book_id'] as String,
      imageUrl: json['image_url'] as String,
      imageType: json['image_type'] as String,
      orderPosition: json['order_position'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'image_url': imageUrl,
      'image_type': imageType,
      'order_position': orderPosition,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
