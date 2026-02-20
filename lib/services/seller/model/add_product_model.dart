class AddProductModel {
  final String? id;
  final String storeId;
  final String productName;
  final String description;
  final double price;
  final int stock;
  final double weight; 
  final String category;
  final List<String> images;
  final DateTime? createdAt;
  final String approvalStatus;

  AddProductModel({
    this.id,
    required this.storeId,
    required this.productName,
    required this.description,
    required this.price,
    required this.stock,
    required this.weight,
    required this.category,
    required this.images,
    this.createdAt,
    this.approvalStatus = 'pending',
  });

  factory AddProductModel.fromJson(Map<String, dynamic> json) {
    return AddProductModel(
      id: json['id'] as String?,
      storeId: json['store_id'] as String,
      productName: json['product_name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] as int,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      approvalStatus: json['approval_status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'product_name': productName,
      'description': description,
      'price': price,
      'stock': stock,
      'weight': weight,
      'category': category,
      'images': images,
      'created_at': createdAt?.toIso8601String(),
      'approval_status': approvalStatus,
    };
  }

  AddProductModel copyWith({
    String? id,
    String? storeId,
    String? productName,
    String? description,
    double? price,
    int? stock,
    double? weight,
    String? category,
    List<String>? images,
    DateTime? createdAt,
    String? approvalStatus,
  }) {
    return AddProductModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      productName: productName ?? this.productName,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      weight: weight ?? this.weight,
      category: category ?? this.category,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }
}
