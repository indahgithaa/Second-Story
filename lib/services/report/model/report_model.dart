import 'package:cloud_firestore/cloud_firestore.dart';

enum ReportStatus {
  open,
  inProgress,
  closed;

  String get value {
    switch (this) {
      case ReportStatus.open:
        return 'open';
      case ReportStatus.inProgress:
        return 'in_progress';
      case ReportStatus.closed:
        return 'closed';
    }
  }

  String get label {
    switch (this) {
      case ReportStatus.open:
        return 'Dibuka';
      case ReportStatus.inProgress:
        return 'Ditangani';
      case ReportStatus.closed:
        return 'Selesai';
    }
  }

  static ReportStatus fromString(String value) {
    switch (value) {
      case 'open':
        return ReportStatus.open;
      case 'in_progress':
        return ReportStatus.inProgress;
      case 'closed':
        return ReportStatus.closed;
      default:
        return ReportStatus.open;
    }
  }
}

enum ReportType {
  book,
  complaint;

  String get value {
    switch (this) {
      case ReportType.book:
        return 'book';
      case ReportType.complaint:
        return 'complaint';
    }
  }

  static ReportType fromString(String value) {
    switch (value) {
      case 'book':
        return ReportType.book;
      case 'complaint':
        return ReportType.complaint;
      default:
        return ReportType.book;
    }
  }
}

class ReportReply {
  final String id;
  final String reportId;
  final String senderId;
  final String senderName;
  final String senderRole; // 'buyer' or 'admin'
  final String message;
  final List<String> attachmentUrls;
  final DateTime createdAt;

  ReportReply({
    required this.id,
    required this.reportId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    this.attachmentUrls = const [],
    required this.createdAt,
  });

  factory ReportReply.fromFirestore(String id, Map<String, dynamic> data) {
    return ReportReply(
      id: id,
      reportId: data['report_id'] as String? ?? '',
      senderId: data['sender_id'] as String? ?? '',
      senderName: data['sender_name'] as String? ?? '',
      senderRole: data['sender_role'] as String? ?? 'buyer',
      message: data['message'] as String? ?? '',
      attachmentUrls: List<String>.from(data['attachment_urls'] ?? []),
      createdAt: data['created_at'] is Timestamp
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['created_at'] ?? 0),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'report_id': reportId,
      'sender_id': senderId,
      'sender_name': senderName,
      'sender_role': senderRole,
      'message': message,
      'attachment_urls': attachmentUrls,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  ReportReply copyWith({
    String? id,
    String? reportId,
    String? senderId,
    String? senderName,
    String? senderRole,
    String? message,
    List<String>? attachmentUrls,
    DateTime? createdAt,
  }) {
    return ReportReply(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      message: message ?? this.message,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ReportBookInfo {
  final String bookId;
  final String title;
  final double price;
  final String? coverImageUrl;
  final String sellerName;
  final String sellerId;

  ReportBookInfo({
    required this.bookId,
    required this.title,
    required this.price,
    this.coverImageUrl,
    required this.sellerName,
    required this.sellerId,
  });

  factory ReportBookInfo.fromJson(Map<String, dynamic> json) {
    return ReportBookInfo(
      bookId: json['book_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      coverImageUrl: json['cover_image_url'] as String?,
      sellerName: json['seller_name'] as String? ?? '',
      sellerId: json['seller_id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'title': title,
      'price': price,
      'cover_image_url': coverImageUrl,
      'seller_name': sellerName,
      'seller_id': sellerId,
    };
  }
}

class ReportModel {
  final String id;
  final String ticketNumber;
  final ReportType type;
  final ReportStatus status;

  // For book reports
  final ReportBookInfo? bookInfo;

  // For complaints
  final String? category;
  final String? topic;

  // Common fields
  final String? title;
  final String description;
  final List<String> attachmentUrls;

  // Reporter info
  final String reporterId;
  final String reporterName;

  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  // Replies
  final List<ReportReply> replies;
  final bool hasUnreadReply;
  final String? lastReplyBy; // 'buyer' or 'admin'

  ReportModel({
    required this.id,
    required this.ticketNumber,
    required this.type,
    this.status = ReportStatus.open,
    this.bookInfo,
    this.category,
    this.topic,
    this.title,
    required this.description,
    this.attachmentUrls = const [],
    required this.reporterId,
    required this.reporterName,
    required this.createdAt,
    required this.updatedAt,
    this.replies = const [],
    this.hasUnreadReply = false,
    this.lastReplyBy,
  });

  factory ReportModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ReportModel(
      id: id,
      ticketNumber: data['ticket_number'] as String? ?? '',
      type: ReportType.fromString(data['type'] as String? ?? 'book'),
      status: ReportStatus.fromString(data['status'] as String? ?? 'open'),
      bookInfo: data['book_info'] != null
          ? ReportBookInfo.fromJson(data['book_info'] as Map<String, dynamic>)
          : null,
      category: data['category'] as String?,
      topic: data['topic'] as String?,
      title: data['title'] as String?,
      description: data['description'] as String? ?? '',
      attachmentUrls: List<String>.from(data['attachment_urls'] ?? []),
      reporterId: data['reporter_id'] as String? ?? '',
      reporterName: data['reporter_name'] as String? ?? '',
      createdAt: data['created_at'] is Timestamp
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['created_at'] ?? 0),
      updatedAt: data['updated_at'] is Timestamp
          ? (data['updated_at'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['updated_at'] ?? 0),
      hasUnreadReply: data['has_unread_reply'] as bool? ?? false,
      lastReplyBy: data['last_reply_by'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ticket_number': ticketNumber,
      'type': type.value,
      'status': status.value,
      'book_info': bookInfo?.toJson(),
      'category': category,
      'topic': topic,
      'title': title,
      'description': description,
      'attachment_urls': attachmentUrls,
      'reporter_id': reporterId,
      'reporter_name': reporterName,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'has_unread_reply': hasUnreadReply,
      'last_reply_by': lastReplyBy,
    };
  }

  ReportModel copyWith({
    String? id,
    String? ticketNumber,
    ReportType? type,
    ReportStatus? status,
    ReportBookInfo? bookInfo,
    String? category,
    String? topic,
    String? title,
    String? description,
    List<String>? attachmentUrls,
    String? reporterId,
    String? reporterName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ReportReply>? replies,
    bool? hasUnreadReply,
    String? lastReplyBy,
  }) {
    return ReportModel(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      type: type ?? this.type,
      status: status ?? this.status,
      bookInfo: bookInfo ?? this.bookInfo,
      category: category ?? this.category,
      topic: topic ?? this.topic,
      title: title ?? this.title,
      description: description ?? this.description,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      replies: replies ?? this.replies,
      hasUnreadReply: hasUnreadReply ?? this.hasUnreadReply,
      lastReplyBy: lastReplyBy ?? this.lastReplyBy,
    );
  }
}
