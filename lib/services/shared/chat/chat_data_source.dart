import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/chat_model.dart';

class ChatDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _currentUserId => _auth.currentUser?.uid;
  String? get _currentUserName => _auth.currentUser?.displayName;
  String? get _currentUserPhoto => _auth.currentUser?.photoURL;

  Future<Either<ErrorResponse, ChatRoomModel>> getOrCreateChatRoom({
    required String otherUserId,
    required String otherUserName,
    String? otherUserAvatar,
    String? contextId,
    String? contextName,
    String? contextAvatar,
  }) async {
    try {
      final selfId = contextId ?? _currentUserId;
      if (selfId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final query = await _firestore
          .collection('chat_rooms')
          .where('participants', arrayContains: selfId)
          .get();

      for (final doc in query.docs) {
        final data = doc.data();
        final participants = List<String>.from(data['participants'] ?? []);
        if (participants.length == 2 &&
            participants.contains(otherUserId) &&
            participants.contains(selfId)) {
          return Right(ChatRoomModel.fromJson({...data, 'id': doc.id}));
        }
      }

      final now = DateTime.now();
      final selfName = contextName ?? _currentUserName ?? 'Pengguna';
      final selfAvatar = contextAvatar ?? (contextId == null ? _currentUserPhoto : null);
      final roomData = {
        'participants': [selfId, otherUserId],
        'participant_names': {
          selfId: selfName,
          otherUserId: otherUserName,
        },
        'participant_avatars': {
          selfId: selfAvatar,
          otherUserId: otherUserAvatar,
        },
        'last_message': null,
        'last_message_at': null,
        'last_message_sender_id': null,
        'unread_count': {selfId: 0, otherUserId: 0},
        'created_at': Timestamp.fromDate(now),
        'updated_at': Timestamp.fromDate(now),
      };

      final docRef = await _firestore.collection('chat_rooms').add(roomData);
      return Right(ChatRoomModel.fromJson({...roomData, 'id': docRef.id}));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membuka chat: $e'));
    }
  }

  Future<Either<ErrorResponse, List<ChatRoomModel>>> getChatRooms({
    String? contextId,
  }) async {
    try {
      final selfId = contextId ?? _currentUserId;
      if (selfId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final query = await _firestore
          .collection('chat_rooms')
          .where('participants', arrayContains: selfId)
          .get();

      final rooms = query.docs
          .map((doc) => ChatRoomModel.fromJson({...doc.data(), 'id': doc.id}))
          .where((room) => room.lastMessage != null && room.lastMessage!.isNotEmpty)
          .toList();
      rooms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return Right(rooms);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat daftar chat: $e'));
    }
  }

  Stream<List<ChatMessageModel>> getMessagesStream(String roomId) {
    return _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('created_at', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessageModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<Either<ErrorResponse, ChatMessageModel>> sendMessage({
    required String roomId,
    required String message,
    String? contextId,
    String? contextName,
  }) async {
    try {
      final selfId = contextId ?? _currentUserId;
      if (selfId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final now = DateTime.now();
      final selfName = contextName ?? _currentUserName ?? 'Pengguna';

      final messageData = {
        'sender_id': selfId,
        'sender_name': selfName,
        'message': message,
        'created_at': Timestamp.fromDate(now),
        'is_read': false,
      };

      final docRef = await _firestore
          .collection('chat_rooms')
          .doc(roomId)
          .collection('messages')
          .add(messageData);

      final roomDoc = await _firestore.collection('chat_rooms').doc(roomId).get();
      final roomData = roomDoc.data();
      if (roomData != null) {
        final participants = List<String>.from(roomData['participants'] ?? []);
        final unreadCount = Map<String, dynamic>.from(roomData['unread_count'] ?? {});

        for (final participant in participants) {
          if (participant != selfId) {
            unreadCount[participant] = (unreadCount[participant] as int? ?? 0) + 1;
          }
        }

        await _firestore.collection('chat_rooms').doc(roomId).update({
          'last_message': message,
          'last_message_at': Timestamp.fromDate(now),
          'last_message_sender_id': selfId,
          'unread_count': unreadCount,
          'updated_at': Timestamp.fromDate(now),
        });
      }

      return Right(ChatMessageModel.fromJson({...messageData, 'id': docRef.id}));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengirim pesan: $e'));
    }
  }

  Future<void> markAsRead(String roomId, {String? contextId}) async {
    try {
      final selfId = contextId ?? _currentUserId;
      if (selfId == null) return;

      await _firestore.collection('chat_rooms').doc(roomId).update({
        'unread_count.$selfId': 0,
      });
    } catch (_) {}
  }

  Stream<int> getUnreadCountStream({String? contextId}) {
    final selfId = contextId ?? _currentUserId;
    if (selfId == null) return Stream.value(0);

    return _firestore
        .collection('chat_rooms')
        .where('participants', arrayContains: selfId)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final unreadCount = Map<String, dynamic>.from(data['unread_count'] ?? {});
        total += (unreadCount[selfId] as int? ?? 0);
      }
      return total;
    });
  }
}
