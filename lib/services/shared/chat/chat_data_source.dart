import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'model/chat_model.dart';

class ChatDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _currentUserId => _auth.currentUser?.uid;

  Future<Either<ErrorResponse, ChatRoomModel>> getOrCreateChatRoom({
    required String otherUserId,
    required String otherUserName,
    String? otherUserAvatar,
    String? currentUserName,
    String? currentUserAvatar,
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final query = await _firestore
          .collection('chat_rooms')
          .where('participants', arrayContains: userId)
          .get();

      for (final doc in query.docs) {
        final data = doc.data();
        final participants = List<String>.from(data['participants'] ?? []);
        if (participants.contains(otherUserId)) {
          return Right(ChatRoomModel.fromJson({...data, 'id': doc.id}));
        }
      }

      final now = DateTime.now();
      final userName = currentUserName ?? _auth.currentUser?.displayName ?? 'Pengguna';
      final roomData = {
        'participants': [userId, otherUserId],
        'participant_names': {
          userId: userName,
          otherUserId: otherUserName,
        },
        'participant_avatars': {
          userId: currentUserAvatar ?? _auth.currentUser?.photoURL,
          otherUserId: otherUserAvatar,
        },
        'last_message': null,
        'last_message_at': null,
        'last_message_sender_id': null,
        'unread_count': {userId: 0, otherUserId: 0},
        'created_at': Timestamp.fromDate(now),
        'updated_at': Timestamp.fromDate(now),
      };

      final docRef = await _firestore.collection('chat_rooms').add(roomData);
      return Right(ChatRoomModel.fromJson({...roomData, 'id': docRef.id}));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membuka chat: $e'));
    }
  }

  Future<Either<ErrorResponse, List<ChatRoomModel>>> getChatRooms() async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final query = await _firestore
          .collection('chat_rooms')
          .where('participants', arrayContains: userId)
          .orderBy('updated_at', descending: true)
          .get();

      final rooms = query.docs
          .map((doc) => ChatRoomModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      return Right(rooms);
    } catch (e) {
      try {
        final userId = _currentUserId!;
        final query = await _firestore
            .collection('chat_rooms')
            .where('participants', arrayContains: userId)
            .get();

        final rooms = query.docs
            .map((doc) => ChatRoomModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
        rooms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        return Right(rooms);
      } catch (e2) {
        return Left(ErrorResponse(code: 500, message: 'Gagal memuat daftar chat: $e2'));
      }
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
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final now = DateTime.now();
      final userName = _auth.currentUser?.displayName ?? 'Pengguna';

      final messageData = {
        'sender_id': userId,
        'sender_name': userName,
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
          if (participant != userId) {
            unreadCount[participant] = (unreadCount[participant] as int? ?? 0) + 1;
          }
        }

        await _firestore.collection('chat_rooms').doc(roomId).update({
          'last_message': message,
          'last_message_at': Timestamp.fromDate(now),
          'last_message_sender_id': userId,
          'unread_count': unreadCount,
          'updated_at': Timestamp.fromDate(now),
        });
      }

      return Right(ChatMessageModel.fromJson({...messageData, 'id': docRef.id}));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengirim pesan: $e'));
    }
  }

  Future<void> markAsRead(String roomId) async {
    try {
      final userId = _currentUserId;
      if (userId == null) return;

      await _firestore.collection('chat_rooms').doc(roomId).update({
        'unread_count.$userId': 0,
      });
    } catch (_) {}
  }
}
