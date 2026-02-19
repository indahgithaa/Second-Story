enum UserRole {
  buyer('buyer', 'Buyer'),
  seller('seller', 'Seller'),
  admin('admin', 'Admin'),
  superAdmin('super_admin', 'Super Admin');

  final String value;
  final String displayName;

  const UserRole(this.value, this.displayName);

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'buyer':
        return UserRole.buyer;
      case 'seller':
        return UserRole.seller;
      case 'admin':
        return UserRole.admin;
      case 'super_admin':
        return UserRole.superAdmin;
      default:
        return UserRole.buyer;
    }
  }

  bool get isBuyer => this == UserRole.buyer;
  bool get isSeller => this == UserRole.seller || this == UserRole.admin || this == UserRole.superAdmin;
  bool get isAdmin => this == UserRole.admin || this == UserRole.superAdmin;
  bool get isSuperAdmin => this == UserRole.superAdmin;

  bool canManageUsers() => isAdmin;

  bool canApproveBooks() => isAdmin;

  bool canHandleComplaints() => isAdmin;

  bool canVerifySellers() => isAdmin;

  bool canPromoteUsers() => isSuperAdmin;
}
