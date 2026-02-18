class SellerVerificationModel {
  final String? id;
  final String userId;
  final String fullName;
  final String birthDate;
  final String email;
  final String phoneNumber;
  final String storeAddressId;
  final List<String> shippingTypes; // Store shipping service IDs
  final String verificationStatus;
  final DateTime? submittedAt;
  final DateTime? verifiedAt;

  SellerVerificationModel({
    this.id,
    required this.userId,
    required this.fullName,
    required this.birthDate,
    required this.email,
    required this.phoneNumber,
    required this.storeAddressId,
    required this.shippingTypes,
    this.verificationStatus = 'pending',
    this.submittedAt,
    this.verifiedAt,
  });

  factory SellerVerificationModel.fromJson(Map<String, dynamic> json) {
    return SellerVerificationModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      birthDate: json['birth_date'] as String,
      email: json['email'] as String,
      phoneNumber: json['phone_number'] as String,
      storeAddressId: json['store_address_id'] as String,
      shippingTypes: (json['shipping_types'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      submittedAt: json['submitted_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['submitted_at'] as int)
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['verified_at'] as int)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'full_name': fullName,
      'birth_date': birthDate,
      'email': email,
      'phone_number': phoneNumber,
      'store_address_id': storeAddressId,
      'shipping_types': shippingTypes,
      'verification_status': verificationStatus,
      'submitted_at': submittedAt?.millisecondsSinceEpoch,
      'verified_at': verifiedAt?.millisecondsSinceEpoch,
    };
  }

  SellerVerificationModel copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? birthDate,
    String? email,
    String? phoneNumber,
    String? storeAddressId,
    List<String>? shippingTypes,
    String? verificationStatus,
    DateTime? submittedAt,
    DateTime? verifiedAt,
  }) {
    return SellerVerificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      storeAddressId: storeAddressId ?? this.storeAddressId,
      shippingTypes: shippingTypes ?? this.shippingTypes,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      submittedAt: submittedAt ?? this.submittedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}
