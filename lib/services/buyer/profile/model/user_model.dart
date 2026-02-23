class UserModel {
  final String id;
  final String fullname;
  final String email;
  final String? phone;
  final String role;
  final int sellerVerificationLevel;
  final double trustScore;
  final int totalTransactions;
  final int unresolvedComplaints;
  final bool profileCompleted;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double balance;
  final String? profileImageUrl;

  UserModel({
    required this.id,
    required this.fullname,
    required this.email,
    this.phone,
    this.role = 'buyer',
    this.sellerVerificationLevel = 0,
    this.trustScore = 0,
    this.totalTransactions = 0,
    this.unresolvedComplaints = 0,
    this.profileCompleted = false,
    this.emailVerified = false,
    this.phoneVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.balance = 0,
    this.profileImageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullname: json['fullname'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'buyer',
      sellerVerificationLevel: json['seller_verification_level'] as int? ?? 0,
      trustScore: (json['trust_score'] as num?)?.toDouble() ?? 0,
      totalTransactions: json['total_transactions'] as int? ?? 0,
      unresolvedComplaints: json['unresolved_complaints'] as int? ?? 0,
      profileCompleted: json['profile_completed'] as bool? ?? false,
      emailVerified: json['email_verified'] as bool? ?? false,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'email': email,
      'phone': phone,
      'role': role,
      'seller_verification_level': sellerVerificationLevel,
      'trust_score': trustScore,
      'total_transactions': totalTransactions,
      'unresolved_complaints': unresolvedComplaints,
      'profile_completed': profileCompleted,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'balance': balance,
      'profile_image_url': profileImageUrl,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullname,
    String? email,
    String? phone,
    String? role,
    int? sellerVerificationLevel,
    double? trustScore,
    int? totalTransactions,
    int? unresolvedComplaints,
    bool? profileCompleted,
    bool? emailVerified,
    bool? phoneVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? balance,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullname: fullname ?? this.fullname,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      sellerVerificationLevel: sellerVerificationLevel ?? this.sellerVerificationLevel,
      trustScore: trustScore ?? this.trustScore,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      unresolvedComplaints: unresolvedComplaints ?? this.unresolvedComplaints,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      balance: balance ?? this.balance,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
