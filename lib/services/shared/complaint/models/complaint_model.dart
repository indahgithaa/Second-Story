enum ComplaintStatus {
  open('open', 'Open'),
  investigating('investigating', 'Investigating'),
  resolved('resolved', 'Resolved'),
  closed('closed', 'Closed');

  final String value;
  final String displayName;

  const ComplaintStatus(this.value, this.displayName);

  static ComplaintStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return ComplaintStatus.open;
      case 'investigating':
        return ComplaintStatus.investigating;
      case 'resolved':
        return ComplaintStatus.resolved;
      case 'closed':
        return ComplaintStatus.closed;
      default:
        return ComplaintStatus.open;
    }
  }

  bool get isOpen => this == ComplaintStatus.open;
  bool get isInvestigating => this == ComplaintStatus.investigating;
  bool get isResolved => this == ComplaintStatus.resolved;
  bool get isClosed => this == ComplaintStatus.closed;
}

class ComplaintModel {
  final String id;
  final String userId;
  final String userEmail;
  final String userName;
  final String subject;
  final String description;
  final String? relatedBookId;
  final String? relatedSellerId;
  final String? orderId;
  final ComplaintStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminResponse;
  final String? resolution;
  final String? handledByAdminId;
  final DateTime? resolvedAt;
  final List<String>? imageUrls;

  ComplaintModel({
    required this.id,
    required this.userId,
    this.userEmail = '',
    this.userName = '',
    required this.subject,
    required this.description,
    this.relatedBookId,
    this.relatedSellerId,
    this.orderId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.adminResponse,
    this.resolution,
    this.handledByAdminId,
    this.resolvedAt,
    this.imageUrls,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userEmail: json['user_email'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      relatedBookId: json['related_book_id'] as String?,
      relatedSellerId: json['related_seller_id'] as String?,
      orderId: json['order_id'] as String?,
      status: ComplaintStatus.fromString(json['status'] as String? ?? 'open'),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      adminResponse: json['admin_response'] as String?,
      resolution: json['resolution'] as String?,
      handledByAdminId: json['handled_by_admin_id'] as String?,
      resolvedAt: json['resolved_at'] != null
          ? _parseDateTime(json['resolved_at'])
          : null,
      imageUrls: json['image_urls'] != null
          ? List<String>.from(json['image_urls'] as List)
          : null,
    );
  }

  /// Factory for Firestore documents using camelCase keys.
  factory ComplaintModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ComplaintModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      description: data['description'] as String? ?? '',
      relatedBookId: data['relatedBookId'] as String?,
      relatedSellerId: data['relatedSellerId'] as String?,
      orderId: data['orderId'] as String?,
      status: ComplaintStatus.fromString(data['status'] as String? ?? 'open'),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt'] ?? data['createdAt']),
      adminResponse: data['adminResponse'] as String?,
      resolution: data['resolution'] as String?,
      handledByAdminId: data['handledByAdminId'] as String?,
      resolvedAt: data['resolvedAt'] != null
          ? _parseDateTime(data['resolvedAt'])
          : null,
      imageUrls: data['evidenceUrls'] != null
          ? List<String>.from(data['evidenceUrls'] as List)
          : (data['imageUrls'] != null
              ? List<String>.from(data['imageUrls'] as List)
              : null),
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.parse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_email': userEmail,
      'user_name': userName,
      'subject': subject,
      'description': description,
      'related_book_id': relatedBookId,
      'related_seller_id': relatedSellerId,
      'order_id': orderId,
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'admin_response': adminResponse,
      'resolution': resolution,
      'handled_by_admin_id': handledByAdminId,
      'resolved_at': resolvedAt?.toIso8601String(),
      'image_urls': imageUrls,
    };
  }

  ComplaintModel copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? userName,
    String? subject,
    String? description,
    String? relatedBookId,
    String? relatedSellerId,
    String? orderId,
    ComplaintStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? adminResponse,
    String? resolution,
    String? handledByAdminId,
    DateTime? resolvedAt,
    List<String>? imageUrls,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      relatedBookId: relatedBookId ?? this.relatedBookId,
      relatedSellerId: relatedSellerId ?? this.relatedSellerId,
      orderId: orderId ?? this.orderId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminResponse: adminResponse ?? this.adminResponse,
      resolution: resolution ?? this.resolution,
      handledByAdminId: handledByAdminId ?? this.handledByAdminId,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }

  bool get isOpen => status == ComplaintStatus.open;
  bool get isResolved =>
      status == ComplaintStatus.resolved || status == ComplaintStatus.closed;
}
