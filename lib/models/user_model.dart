class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String role;
  final bool isAdmin;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String sellerLevel;
  final String? photoUrl;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.role = 'buyer',
    this.isAdmin = false,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.sellerLevel = 'unverified',
    this.photoUrl,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'],
      role: data['role'] ?? 'buyer',
      isAdmin: data['isAdmin'] ?? false,
      isEmailVerified: data['isEmailVerified'] ?? false,
      isPhoneVerified: data['isPhoneVerified'] ?? false,
      sellerLevel: data['sellerLevel'] ?? 'unverified',
      photoUrl: data['photoUrl'],
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'role': role,
      'isAdmin': isAdmin,
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      'sellerLevel': sellerLevel,
      'photoUrl': photoUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? role,
    bool? isAdmin,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    String? sellerLevel,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isAdmin: isAdmin ?? this.isAdmin,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      sellerLevel: sellerLevel ?? this.sellerLevel,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get canSell => role == 'seller' || role == 'admin';
  bool get isTrustedSeller => sellerLevel == 'trusted';
  bool get isBasicVerified => sellerLevel == 'basic';
  int get maxActiveListings {
    switch (sellerLevel) {
      case 'unverified':
        return 3;
      case 'basic':
        return 10;
      case 'trusted':
        return 50;
      default:
        return 0;
    }
  }
}
