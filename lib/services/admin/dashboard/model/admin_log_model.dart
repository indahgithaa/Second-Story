class AdminLogModel {
  final String id;
  final String adminId;
  final String action;
  final String? targetId;
  final String? targetType;
  final Map<String, dynamic>? oldValue;
  final Map<String, dynamic>? newValue;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  AdminLogModel({
    required this.id,
    required this.adminId,
    required this.action,
    this.targetId,
    this.targetType,
    this.oldValue,
    this.newValue,
    this.metadata,
    required this.createdAt,
  });

  factory AdminLogModel.fromJson(Map<String, dynamic> json) {
    return AdminLogModel(
      id: json['id'] as String,
      adminId: json['admin_id'] as String,
      action: json['action'] as String,
      targetId: json['target_id'] as String?,
      targetType: json['target_type'] as String?,
      oldValue: json['old_value'] as Map<String, dynamic>?,
      newValue: json['new_value'] as Map<String, dynamic>?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'action': action,
      'target_id': targetId,
      'target_type': targetType,
      'old_value': oldValue,
      'new_value': newValue,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
