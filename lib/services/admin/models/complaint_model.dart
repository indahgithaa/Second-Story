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
  final ComplaintStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminResponse;
  final String? handledByAdminId;
  final DateTime? resolvedAt;
  final List<String>? imageUrls;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.subject,
    required this.description,
    this.relatedBookId,
    this.relatedSellerId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.adminResponse,
    this.handledByAdminId,
    this.resolvedAt,
    this.imageUrls,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userEmail: json['user_email'] as String,
      userName: json['user_name'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String,
      relatedBookId: json['related_book_id'] as String?,
      relatedSellerId: json['related_seller_id'] as String?,
      status: ComplaintStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      adminResponse: json['admin_response'] as String?,
      handledByAdminId: json['handled_by_admin_id'] as String?,
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
      imageUrls: json['image_urls'] != null
          ? List<String>.from(json['image_urls'] as List)
          : null,
    );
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
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'admin_response': adminResponse,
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
    ComplaintStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? adminResponse,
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
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminResponse: adminResponse ?? this.adminResponse,
      handledByAdminId: handledByAdminId ?? this.handledByAdminId,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }
}
