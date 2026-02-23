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
    this.userName = '',
    this.userEmail = '',
    required this.fullName,
    required this.phoneNumber,
    this.address = '',
    this.shippingServices = const [],
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.reviewedByAdminId,
    this.rejectionReason,
    this.reviewedAt,
  });

  factory SellerVerificationRequest.fromJson(Map<String, dynamic> json) {
    return SellerVerificationRequest(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      userEmail: json['user_email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      address: json['address'] as String? ?? '',
      shippingServices: json['shipping_services'] != null
          ? List<String>.from(json['shipping_services'] as List)
          : [],
      status: VerificationStatus.fromString(json['status'] as String? ?? 'pending'),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      reviewedByAdminId: json['reviewed_by_admin_id'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? _parseDateTime(json['reviewed_at'])
          : null,
    );
  }

  /// Factory for Firestore documents using camelCase keys.
  factory SellerVerificationRequest.fromFirestore(
      String id, Map<String, dynamic> data) {
    return SellerVerificationRequest(
      id: id,
      userId: data['userId'] as String? ?? '',
      userName: data['businessName'] as String? ?? data['userName'] as String? ?? '',
      userEmail: data['email'] as String? ?? data['userEmail'] as String? ?? '',
      fullName: data['businessName'] as String? ?? data['fullName'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      address: data['address'] as String? ?? '',
      shippingServices: data['shippingServices'] != null
          ? List<String>.from(data['shippingServices'] as List)
          : [],
      status: VerificationStatus.fromString(data['status'] as String? ?? 'pending'),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt'] ?? data['createdAt']),
      reviewedByAdminId: data['reviewedBy'] as String? ?? data['reviewedByAdminId'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
      reviewedAt: data['reviewedAt'] != null
          ? _parseDateTime(data['reviewedAt'])
          : null,
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.parse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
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

  bool get isPending => status.isPending;
  bool get isApproved => status.isApproved;
  bool get isRejected => status.isRejected;
}
