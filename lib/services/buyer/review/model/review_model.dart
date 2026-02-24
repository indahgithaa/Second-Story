import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewBookInfo {
  final String bookId;
  final String title;
  final double price;
  final String? coverImageUrl;
  final String sellerName;
  final String sellerId;
  final String? storeId;

  ReviewBookInfo({
    required this.bookId,
    required this.title,
    required this.price,
    this.coverImageUrl,
    required this.sellerName,
    required this.sellerId,
    this.storeId,
  });

  factory ReviewBookInfo.fromJson(Map<String, dynamic> json) {
    return ReviewBookInfo(
      bookId: json['book_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      coverImageUrl: json['cover_image_url'] as String?,
      sellerName: json['seller_name'] as String? ?? '',
      sellerId: json['seller_id'] as String? ?? '',
      storeId: json['store_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'title': title,
      'price': price,
      'cover_image_url': coverImageUrl,
      'seller_name': sellerName,
      'seller_id': sellerId,
      'store_id': storeId,
    };
  }
}

class ReviewModel {
  final String id;
  final String orderId;
  final String userId;
  final String userName;
  final ReviewBookInfo bookInfo;
  final int rating;
  final String review;
  final String? sellerReply;
  final DateTime? sellerReplyAt;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.bookInfo,
    required this.rating,
    required this.review,
    this.sellerReply,
    this.sellerReplyAt,
    required this.createdAt,
  });

  factory ReviewModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ReviewModel(
      id: id,
      orderId: data['order_id'] as String? ?? '',
      userId: data['user_id'] as String? ?? '',
      userName: data['user_name'] as String? ?? '',
      bookInfo: ReviewBookInfo.fromJson(
        data['book_info'] as Map<String, dynamic>? ?? {},
      ),
      rating: (data['rating'] as num?)?.toInt() ?? 0,
      review: data['review'] as String? ?? '',
      sellerReply: data['seller_reply'] as String?,
      sellerReplyAt: data['seller_reply_at'] is Timestamp
          ? (data['seller_reply_at'] as Timestamp).toDate()
          : null,
      createdAt: data['created_at'] is Timestamp
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['created_at'] ?? 0),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'order_id': orderId,
      'user_id': userId,
      'user_name': userName,
      'book_info': bookInfo.toJson(),
      'rating': rating,
      'review': review,
      'seller_reply': sellerReply,
      'seller_reply_at': sellerReplyAt != null
          ? Timestamp.fromDate(sellerReplyAt!)
          : null,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  ReviewModel copyWith({
    String? id,
    String? orderId,
    String? userId,
    String? userName,
    ReviewBookInfo? bookInfo,
    int? rating,
    String? review,
    String? sellerReply,
    DateTime? sellerReplyAt,
    DateTime? createdAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      bookInfo: bookInfo ?? this.bookInfo,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      sellerReply: sellerReply ?? this.sellerReply,
      sellerReplyAt: sellerReplyAt ?? this.sellerReplyAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get hasSellerReply => sellerReply != null && sellerReply!.isNotEmpty;
}
