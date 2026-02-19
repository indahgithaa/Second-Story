class AdminStatisticsModel {
  final int totalUsers;
  final int totalBuyers;
  final int totalSellers;
  final int totalAdmins;
  final int pendingBooks;
  final int approvedBooks;
  final int pendingVerifications;
  final int openComplaints;
  final int myActionsToday;

  AdminStatisticsModel({
    required this.totalUsers,
    required this.totalBuyers,
    required this.totalSellers,
    required this.totalAdmins,
    required this.pendingBooks,
    required this.approvedBooks,
    required this.pendingVerifications,
    required this.openComplaints,
    required this.myActionsToday,
  });

  factory AdminStatisticsModel.fromJson(Map<String, dynamic> json) {
    return AdminStatisticsModel(
      totalUsers: json['total_users'] as int,
      totalBuyers: json['total_buyers'] as int,
      totalSellers: json['total_sellers'] as int,
      totalAdmins: json['total_admins'] as int,
      pendingBooks: json['pending_books'] as int,
      approvedBooks: json['approved_books'] as int,
      pendingVerifications: json['pending_verifications'] as int,
      openComplaints: json['open_complaints'] as int,
      myActionsToday: json['my_actions_today'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_users': totalUsers,
      'total_buyers': totalBuyers,
      'total_sellers': totalSellers,
      'total_admins': totalAdmins,
      'pending_books': pendingBooks,
      'approved_books': approvedBooks,
      'pending_verifications': pendingVerifications,
      'open_complaints': openComplaints,
      'my_actions_today': myActionsToday,
    };
  }
}
