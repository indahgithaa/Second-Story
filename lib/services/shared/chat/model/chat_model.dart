import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String id;
  final List<String> participants;
  final Map<String, String> participantNames;
  final Map<String, String?> participantAvatars;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatRoomModel({
    required this.id,
    required this.participants,
    required this.participantNames,
    this.participantAvatars = const {},
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSenderId,
    this.unreadCount = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['id'] as String,
      participants: List<String>.from(json['participants'] ?? []),
      participantNames: Map<String, String>.from(json['participant_names'] ?? {}),
      participantAvatars: Map<String, String?>.from(json['participant_avatars'] ?? {}),
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? (json['last_message_at'] is Timestamp
              ? (json['last_message_at'] as Timestamp).toDate()
              : DateTime.parse(json['last_message_at'] as String))
          : null,
      lastMessageSenderId: json['last_message_sender_id'] as String?,
      unreadCount: Map<String, int>.from(json['unread_count'] ?? {}),
      createdAt: json['created_at'] is Timestamp
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] is Timestamp
          ? (json['updated_at'] as Timestamp).toDate()
          : DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': participants,
      'participant_names': participantNames,
      'participant_avatars': participantAvatars,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
      'last_message_sender_id': lastMessageSenderId,
      'unread_count': unreadCount,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  String otherUserName(String currentUserId) {
    final otherId = participants.firstWhere((id) => id != currentUserId, orElse: () => '');
    return participantNames[otherId] ?? 'Pengguna';
  }

  String? otherUserAvatar(String currentUserId) {
    final otherId = participants.firstWhere((id) => id != currentUserId, orElse: () => '');
    return participantAvatars[otherId];
  }

  String otherUserId(String currentUserId) {
    return participants.firstWhere((id) => id != currentUserId, orElse: () => '');
  }

  int unreadCountFor(String userId) {
    return unreadCount[userId] ?? 0;
  }
}

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      senderName: json['sender_name'] as String? ?? '',
      message: json['message'] as String,
      createdAt: json['created_at'] is Timestamp
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'sender_name': senderName,
      'message': message,
      'created_at': Timestamp.fromDate(createdAt),
      'is_read': isRead,
    };
  }
}
