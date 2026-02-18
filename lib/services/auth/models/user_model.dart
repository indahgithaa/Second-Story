class User {
  final String uid;
  final String email;
  final String fullName;
  final String username;
  final String? profileImageUrl;
  final DateTime createdAt;

  User({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.username,
    this.profileImageUrl,
    required this.createdAt,
  });

  // Convert from Firestore document
  factory User.fromMap(Map<String, dynamic> map, String uid) {
    return User(
      uid: uid,
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      username: map['username'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      createdAt: map['createdAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'username': username,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // Copy with method
  User copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? username,
    String? profileImageUrl,
    DateTime? createdAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
