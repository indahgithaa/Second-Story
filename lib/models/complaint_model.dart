class ComplaintModel {
  final String id;
  final String userId;
  final String orderId;
  final String subject;
  final String description;
  final List<String> evidenceUrls;
  final String status; 
  final String? resolution;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolvedBy; 

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.subject,
    required this.description,
    this.evidenceUrls = const [],
    this.status = 'open',
    this.resolution,
    required this.createdAt,
    this.resolvedAt,
    this.resolvedBy,
  });

  factory ComplaintModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ComplaintModel(
      id: id,
      userId: data['userId'] ?? '',
      orderId: data['orderId'] ?? '',
      subject: data['subject'] ?? '',
      description: data['description'] ?? '',
      evidenceUrls: List<String>.from(data['evidenceUrls'] ?? []),
      status: data['status'] ?? 'open',
      resolution: data['resolution'],
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      resolvedAt: data['resolvedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['resolvedAt'])
          : null,
      resolvedBy: data['resolvedBy'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'orderId': orderId,
      'subject': subject,
      'description': description,
      'evidenceUrls': evidenceUrls,
      'status': status,
      'resolution': resolution,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'resolvedAt': resolvedAt?.millisecondsSinceEpoch,
      'resolvedBy': resolvedBy,
    };
  }

  bool get isOpen => status == 'open';
  bool get isResolved => status == 'resolved' || status == 'closed';
}
