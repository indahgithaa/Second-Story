import 'user_role.dart';

class User {
  final String uid;
  final String email;
  final String username;
  final String? fullName;
  final String? profileImageUrl;
  final String? phoneNumber;
  final String? birthDate;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime createdAt;
  final UserRole role;
  final bool isTrustedSeller;
  final bool isAdminField;
  final String sellerLevel; 
  final bool trustedSellerShown;
  String get displayName => fullName ?? username;
  
  bool get isAdmin => role.isAdmin || isAdminField;
  bool get isSuperAdmin => role.isSuperAdmin;
  bool get isSeller => role.isSeller;

  bool get isProfileComplete {
    return (fullName != null && fullName!.isNotEmpty) &&
        emailVerified &&
        (phoneNumber != null && phoneNumber!.isNotEmpty) &&
        (birthDate != null && birthDate!.isNotEmpty);
  }

  int get verificationLevel {
    if (sellerLevel == 'trusted' || isTrustedSeller) return 2;
    if (isProfileComplete) return 1;
    return 0;
  }

  User({
    required this.uid,
    required this.email,
    required this.username,
    this.fullName,
    this.profileImageUrl,
    this.phoneNumber,
    this.birthDate,
    this.emailVerified = false,
    this.phoneVerified = false,
    required this.createdAt,
    this.role = UserRole.buyer,
    this.isTrustedSeller = false,
    this.isAdminField = false,
    this.sellerLevel = 'unverified',
    this.trustedSellerShown = false,
  });

  factory User.fromMap(Map<String, dynamic> map, String uid) {
    return User(
      uid: uid,
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      fullName: map['fullName'],
      profileImageUrl: map['profileImageUrl'],
      phoneNumber: map['phoneNumber'],
      birthDate: map['birthDate'],
      emailVerified: map['emailVerified'] ?? false,
      phoneVerified: map['phoneVerified'] ?? false,
      createdAt: map['createdAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      role: map['role'] != null 
          ? UserRole.fromString(map['role'] as String)
          : UserRole.buyer,
      isTrustedSeller: map['isTrustedSeller'] ?? false,
      isAdminField: map['isAdmin'] ?? false,
      sellerLevel: map['sellerLevel'] ?? 'unverified',
      trustedSellerShown: map['trustedSellerShown'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'fullName': fullName,
      'profileImageUrl': profileImageUrl,
      'role': role.value,
      'isTrustedSeller': isTrustedSeller,
      'isAdmin': isAdminField,
      'phoneNumber': phoneNumber,
      'birthDate': birthDate,
      'emailVerified': emailVerified,
      'phoneVerified': phoneVerified,
      'sellerLevel': sellerLevel,
      'trustedSellerShown': trustedSellerShown,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  User copyWith({
    String? uid,
    String? email,
    String? username,
    String? fullName,
    String? profileImageUrl,
    String? phoneNumber,
    String? birthDate,
    bool? emailVerified,
    bool? phoneVerified,
    DateTime? createdAt,
    UserRole? role,
    bool? isTrustedSeller,
    bool? isAdminField,
    String? sellerLevel,
    bool? trustedSellerShown,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      birthDate: birthDate ?? this.birthDate,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      isTrustedSeller: isTrustedSeller ?? this.isTrustedSeller,
      isAdminField: isAdminField ?? this.isAdminField,
      sellerLevel: sellerLevel ?? this.sellerLevel,
      trustedSellerShown: trustedSellerShown ?? this.trustedSellerShown,
    );
  }
}
