class StoreModel {
  final String? id;
  final String userId;
  final String storeName;
  final String? storeImageUrl;
  final String? description;
  final String? email;
  final String? phoneNumber;
  final String? storeAddressId; // Reference to ShippingAddressModel
  final double rating;
  final int totalSales;
  final int totalProducts;
  final int totalReviews;
  final String badgeLevel; // 'unverified', 'verified', 'trusted'
  final bool emailVerified;
  final bool phoneVerified;
  final int productListingQuota; // unlimited = -1, limited = positive number
  final DateTime createdAt;
  final DateTime updatedAt;

  StoreModel({
    this.id,
    required this.userId,
    required this.storeName,
    this.storeImageUrl,
    this.description,
    this.email,
    this.phoneNumber,
    this.storeAddressId,
    this.rating = 0.0,
    this.totalSales = 0,
    this.totalProducts = 0,
    this.totalReviews = 0,
    this.badgeLevel = 'unverified',
    this.emailVerified = false,
    this.phoneVerified = false,
    this.productListingQuota = 10, // Default limited to 10 products
    required this.createdAt,
    required this.updatedAt,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      storeName: json['store_name'] as String,
      storeImageUrl: json['store_image_url'] as String?,
      description: json['description'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phone_number'] as String?,
      storeAddressId: json['store_address_id'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalSales: json['total_sales'] as int? ?? 0,
      totalProducts: json['total_products'] as int? ?? 0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      badgeLevel: json['badge_level'] as String? ?? 'unverified',
      emailVerified: json['email_verified'] as bool? ?? false,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      productListingQuota: json['product_listing_quota'] as int? ?? 10,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'store_name': storeName,
      if (storeImageUrl != null) 'store_image_url': storeImageUrl,
      if (description != null) 'description': description,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (storeAddressId != null) 'store_address_id': storeAddressId,
      'rating': rating,
      'total_sales': totalSales,
      'total_products': totalProducts,
      'total_reviews': totalReviews,
      'badge_level': badgeLevel,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
      'product_listing_quota': productListingQuota,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get storeUrl => 'secondstory.id/${id ?? 'store'}';
  
  bool get hasUnlimitedQuota => productListingQuota == -1;
  
  String get badgeLabel {
    switch (badgeLevel) {
      case 'verified':
        return 'Verified Seller';
      case 'trusted':
        return 'Trusted Seller';
      default:
        return 'Unverified Seller';
    }
  }
  
  int get badgeLevelAsInt {
    switch (badgeLevel) {
      case 'trusted':
        return 2;
      case 'verified':
        return 1;
      default:
        return 0;
    }
  }

  StoreModel copyWith({
    String? id,
    String? userId,
    String? storeName,
    String? storeImageUrl,
    String? description,
    String? email,
    String? phoneNumber,
    String? storeAddressId,
    double? rating,
    int? totalSales,
    int? totalProducts,
    int? totalReviews,
    String? badgeLevel,
    bool? emailVerified,
    bool? phoneVerified,
    int? productListingQuota,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StoreModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      storeName: storeName ?? this.storeName,
      storeImageUrl: storeImageUrl ?? this.storeImageUrl,
      description: description ?? this.description,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      storeAddressId: storeAddressId ?? this.storeAddressId,
      rating: rating ?? this.rating,
      totalSales: totalSales ?? this.totalSales,
      totalProducts: totalProducts ?? this.totalProducts,
      totalReviews: totalReviews ?? this.totalReviews,
      badgeLevel: badgeLevel ?? this.badgeLevel,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      productListingQuota: productListingQuota ?? this.productListingQuota,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
