class SellerVerificationModel {
  final String? id;
  final String userId;
  final String businessType; // 'perorangan' or 'badan_usaha'
  final String? ktpImageUrl;
  final String fullName;
  final String nik;
  final bool agreedToTerms;
  final String verificationStatus; // 'pending', 'approved', 'rejected'
  final DateTime? submittedAt;
  final DateTime? verifiedAt;

  SellerVerificationModel({
    this.id,
    required this.userId,
    required this.businessType,
    this.ktpImageUrl,
    required this.fullName,
    required this.nik,
    required this.agreedToTerms,
    this.verificationStatus = 'pending',
    this.submittedAt,
    this.verifiedAt,
  });

  factory SellerVerificationModel.fromJson(Map<String, dynamic> json) {
    return SellerVerificationModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      businessType: json['business_type'] as String,
      ktpImageUrl: json['ktp_image_url'] as String?,
      fullName: json['full_name'] as String,
      nik: json['nik'] as String,
      agreedToTerms: json['agreed_to_terms'] as bool,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      submittedAt: json['submitted_at'] != null
          ? DateTime.parse(json['submitted_at'] as String)
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'business_type': businessType,
      'ktp_image_url': ktpImageUrl,
      'full_name': fullName,
      'nik': nik,
      'agreed_to_terms': agreedToTerms,
      'verification_status': verificationStatus,
      'submitted_at': submittedAt?.toIso8601String(),
      'verified_at': verifiedAt?.toIso8601String(),
    };
  }

  SellerVerificationModel copyWith({
    String? id,
    String? userId,
    String? businessType,
    String? ktpImageUrl,
    String? fullName,
    String? nik,
    bool? agreedToTerms,
    String? verificationStatus,
    DateTime? submittedAt,
    DateTime? verifiedAt,
  }) {
    return SellerVerificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessType: businessType ?? this.businessType,
      ktpImageUrl: ktpImageUrl ?? this.ktpImageUrl,
      fullName: fullName ?? this.fullName,
      nik: nik ?? this.nik,
      agreedToTerms: agreedToTerms ?? this.agreedToTerms,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      submittedAt: submittedAt ?? this.submittedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}
