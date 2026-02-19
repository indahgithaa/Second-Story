enum VerificationStatus {
  pending('pending', 'Pending Review'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected');

  final String value;
  final String displayName;

  const VerificationStatus(this.value, this.displayName);

  static VerificationStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return VerificationStatus.pending;
      case 'approved':
        return VerificationStatus.approved;
      case 'rejected':
        return VerificationStatus.rejected;
      default:
        return VerificationStatus.pending;
    }
  }

  bool get isPending => this == VerificationStatus.pending;
  bool get isApproved => this == VerificationStatus.approved;
  bool get isRejected => this == VerificationStatus.rejected;
}

class SellerVerificationRequest {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String fullName;
  final String phoneNumber;
  final String address;
  final List<String> shippingServices;
  final VerificationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? reviewedByAdminId;
  final String? rejectionReason;
  final DateTime? reviewedAt;

  SellerVerificationRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.shippingServices,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.reviewedByAdminId,
    this.rejectionReason,
    this.reviewedAt,
  });

  factory SellerVerificationRequest.fromJson(Map<String, dynamic> json) {
    return SellerVerificationRequest(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      userEmail: json['user_email'] as String,
      fullName: json['full_name'] as String,
      phoneNumber: json['phone_number'] as String,
      address: json['address'] as String,
      shippingServices: List<String>.from(json['shipping_services'] as List),
      status: VerificationStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      reviewedByAdminId: json['reviewed_by_admin_id'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'address': address,
      'shipping_services': shippingServices,
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'reviewed_by_admin_id': reviewedByAdminId,
      'rejection_reason': rejectionReason,
      'reviewed_at': reviewedAt?.toIso8601String(),
    };
  }

  SellerVerificationRequest copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? fullName,
    String? phoneNumber,
    String? address,
    List<String>? shippingServices,
    VerificationStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? reviewedByAdminId,
    String? rejectionReason,
    DateTime? reviewedAt,
  }) {
    return SellerVerificationRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      shippingServices: shippingServices ?? this.shippingServices,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reviewedByAdminId: reviewedByAdminId ?? this.reviewedByAdminId,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
