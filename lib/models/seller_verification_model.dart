class SellerVerificationModel {
  final String id;
  final String userId;
  final String businessName;
  final String phoneNumber;
  final String idCardUrl;
  final String status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy; 

  SellerVerificationModel({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.phoneNumber,
    required this.idCardUrl,
    this.status = 'pending',
    this.rejectionReason,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
  });

  factory SellerVerificationModel.fromFirestore(
      String id, Map<String, dynamic> data) {
    return SellerVerificationModel(
      id: id,
      userId: data['userId'] ?? '',
      businessName: data['businessName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      idCardUrl: data['idCardUrl'] ?? '',
      status: data['status'] ?? 'pending',
      rejectionReason: data['rejectionReason'],
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      reviewedAt: data['reviewedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['reviewedAt'])
          : null,
      reviewedBy: data['reviewedBy'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'businessName': businessName,
      'phoneNumber': phoneNumber,
      'idCardUrl': idCardUrl,
      'status': status,
      'rejectionReason': rejectionReason,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'reviewedAt': reviewedAt?.millisecondsSinceEpoch,
      'reviewedBy': reviewedBy,
    };
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
}
