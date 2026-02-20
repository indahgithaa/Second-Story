import 'package:cloud_firestore/cloud_firestore.dart';
import 'book_image_model.dart';
import 'book_condition_model.dart';
import 'book_approval_status.dart';

class BookModel {
  final String id;
  final String sellerId;
  final String title;
  final String author;
  final String? description;
  final double price;
  final String conditionLevel;
  final String? genre;
  final String status;
  final bool isActive;
  final int viewsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  final BookApprovalStatus approvalStatus;
  final String? reviewedByAdminId;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  final String? coverImageUrl;
  final SellerInfo? sellerInfo;
  final List<BookImageModel>? images;
  final BookConditionModel? conditionDetail;
  final String? notes;
  
  // Additional book details
  final double? weight;
  final String? bookType;

  BookModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.author,
    this.description,
    required this.price,
    required this.conditionLevel,
    this.genre,
    this.status = 'Available',
    this.isActive = true,
    this.viewsCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.approvalStatus = BookApprovalStatus.pending,
    this.reviewedByAdminId,
    this.reviewedAt,
    this.rejectionReason,
    this.coverImageUrl,
    this.sellerInfo,
    this.images,
    this.conditionDetail,
    this.notes,
    this.weight,
    this.bookType,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    print('Parsing book: ${json['id']} - ${json['product_name'] ?? json['title']}');
    
    DateTime _parseDateTime(dynamic value, DateTime fallback) {
      if (value == null) return fallback;
      try {
        if (value is String) {
          return DateTime.parse(value);
        }
        if (value is Timestamp) {
          return value.toDate();
        }
      } catch (e) {
        print('Error parsing datetime: $e');
      }
      return fallback;
    }

    // Handle both formats: 'title' and 'product_name'
    String title = json['title'] as String? ?? 
                   json['product_name'] as String? ?? 
                   'Untitled';
    
    // Handle both formats: 'seller_id' and 'store_id'
    String sellerId = json['seller_id'] as String? ?? 
                      json['store_id'] as String? ?? 
                      '';
    
    // Handle both formats: 'genre' and 'category'
    String? genre = json['genre'] as String? ?? 
                    json['category'] as String?;

    // Handle images - can be array of strings or array of objects
    List<BookImageModel>? images;
    String? coverImageUrl;
    
    if (json['images'] != null) {
      final imagesData = json['images'];
      if (imagesData is List && imagesData.isNotEmpty) {
        if (imagesData[0] is String) {
          // Array of strings - convert to BookImageModel
          images = imagesData.asMap().entries.map((entry) {
            return BookImageModel(
              id: '${json['id']}_img_${entry.key}',
              bookId: json['id'] as String? ?? '',
              imageUrl: entry.value as String,
              imageType: entry.key == 0 ? 'front_cover' : 'other',
              orderPosition: entry.key,
              createdAt: DateTime.now(),
            );
          }).toList();
          coverImageUrl = imagesData[0] as String;
        } else {
          // Array of objects - parse as BookImageModel
          images = imagesData
              .map((img) => BookImageModel.fromJson(img as Map<String, dynamic>))
              .toList();
          coverImageUrl = images.isNotEmpty ? images[0].imageUrl : null;
        }
      }
    }
    
    // Fallback to cover_image_url if images not available
    coverImageUrl ??= json['cover_image_url'] as String?;

    print('Parsed: $title by ${json['author'] ?? "Unknown"} - ${images?.length ?? 0} images');

    return BookModel(
      id: json['id'] as String? ?? '',
      sellerId: sellerId,
      title: title,
      author: json['author'] as String? ?? 'Unknown',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      conditionLevel: json['condition_level'] as String? ?? 'C',
      genre: genre,
      status: json['status'] as String? ?? 'Available',
      approvalStatus: json['approval_status'] != null
          ? BookApprovalStatus.fromString(json['approval_status'] as String)
          : BookApprovalStatus.pending,
      reviewedByAdminId: json['reviewed_by_admin_id'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? _parseDateTime(json['reviewed_at'], DateTime.now())
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      viewsCount: json['views_count'] as int? ?? 0,
      createdAt: _parseDateTime(json['created_at'], DateTime.now()),
      updatedAt: _parseDateTime(json['updated_at'] ?? json['created_at'], DateTime.now()),
      coverImageUrl: coverImageUrl,
      sellerInfo: json['seller_info'] != null
          ? SellerInfo.fromJson(json['seller_info'] as Map<String, dynamic>)
          : null,
      images: images,
      conditionDetail: json['condition_detail'] != null
          ? BookConditionModel.fromJson(json['condition_detail'] as Map<String, dynamic>)
          : null,
      notes: json['notes'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
      bookType: json['book_type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'title': title,
      'author': author,
      'description': description,
      'approval_status': approvalStatus.value,
      'reviewed_by_admin_id': reviewedByAdminId,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'price': price,
      'condition_level': conditionLevel,
      'genre': genre,
      'status': status,
      'is_active': isActive,
      'views_count': viewsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'cover_image_url': coverImageUrl,
      'seller_info': sellerInfo?.toJson(),
      'images': images?.map((img) => img.toJson()).toList(),
      'condition_detail': conditionDetail?.toJson(),
      'notes': notes,
      'weight': weight,
      'book_type': bookType,
    };
  }

  String get conditionLabel {
    switch (conditionLevel) {
      case 'A':
        return 'Like New';
      case 'B':
        return 'Very Good';
      case 'C':
        return 'Good';
      case 'D':
        return 'Needs Attention';
      default:
        return conditionLevel;
    }
  }
}

class SellerInfo {
  final String id;
  final String fullname;
  final String? location;
  final double trustScore;
  final int totalTransactions;
  final int sellerVerificationLevel;

  SellerInfo({
    required this.id,
    required this.fullname,
    this.location,
    this.trustScore = 0.0,
    this.totalTransactions = 0,
    this.sellerVerificationLevel = 0,
  });

  factory SellerInfo.fromJson(Map<String, dynamic> json) {
    return SellerInfo(
      id: json['id'] as String,
      fullname: json['fullname'] as String,
      location: json['location'] as String?,
      trustScore: (json['trust_score'] as num?)?.toDouble() ?? 0.0,
      totalTransactions: json['total_transactions'] as int? ?? 0,
      sellerVerificationLevel: json['seller_verification_level'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'location': location,
      'trust_score': trustScore,
      'total_transactions': totalTransactions,
      'seller_verification_level': sellerVerificationLevel,
    };
  }

  String get verificationLabel {
    switch (sellerVerificationLevel) {
      case 2:
        return 'Trusted Seller';
      case 1:
        return 'Verified';
      default:
        return 'Unverified';
    }
  }

  bool get isTrustedSeller => sellerVerificationLevel == 2;
  bool get isVerified => sellerVerificationLevel >= 1;
}
