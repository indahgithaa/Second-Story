import 'user_role.dart';

class User {
  final String uid;
  final String email;
  final String username;
  final String? profileImageUrl;
  final String? phoneNumber;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime createdAt;
  final UserRole role;
  final bool isTrustedSeller;
  final bool isAdminField;
  String get fullName => username;
  
  bool get isAdmin => role.isAdmin || isAdminField;
  bool get isSuperAdmin => role.isSuperAdmin;
  bool get isSeller => role.isSeller;

  User({
    required this.uid,
    required this.email,
    required this.username,
    this.profileImageUrl,
    this.phoneNumber,
    this.emailVerified = false,
    this.phoneVerified = false,
    required this.createdAt,
    this.role = UserRole.buyer,
    this.isTrustedSeller = false,
    this.isAdminField = false,
  });

  factory User.fromMap(Map<String, dynamic> map, String uid) {
    return User(
      uid: uid,
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      phoneNumber: map['phoneNumber'],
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
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'profileImageUrl': profileImageUrl,
      'role': role.value,
      'isTrustedSeller': isTrustedSeller,
      'isAdmin': isAdminField,
      'phoneNumber': phoneNumber,
      'emailVerified': emailVerified,
      'phoneVerified': phoneVerified,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  User copyWith({
    String? uid,
    String? email,
    String? username,
    String? profileImageUrl,
    String? phoneNumber,
    bool? emailVerified,
    bool? phoneVerified,
    DateTime? createdAt,
    UserRole? role,
    bool? isTrustedSeller,
    bool? isAdminField,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      username: username ?? this.username,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      isTrustedSeller: isTrustedSeller ?? this.isTrustedSeller,
      isAdminField: isAdminField ?? this.isAdminField,
    );
  }
}
