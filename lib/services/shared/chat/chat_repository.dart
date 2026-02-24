import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'chat_data_source.dart';
import 'model/chat_model.dart';

class ChatRepository {
  final ChatDataSource _dataSource;

  ChatRepository(this._dataSource);

  Future<Either<ErrorResponse, ChatRoomModel>> getOrCreateChatRoom({
    required String otherUserId,
    required String otherUserName,
    String? otherUserAvatar,
    String? contextId,
    String? contextName,
    String? contextAvatar,
  }) async {
    return await _dataSource.getOrCreateChatRoom(
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      otherUserAvatar: otherUserAvatar,
      contextId: contextId,
      contextName: contextName,
      contextAvatar: contextAvatar,
    );
  }

  Future<Either<ErrorResponse, List<ChatRoomModel>>> getChatRooms({
    String? contextId,
  }) async {
    return await _dataSource.getChatRooms(contextId: contextId);
  }

  Stream<List<ChatMessageModel>> getMessagesStream(String roomId) {
    return _dataSource.getMessagesStream(roomId);
  }

  Future<Either<ErrorResponse, ChatMessageModel>> sendMessage({
    required String roomId,
    required String message,
    String? contextId,
    String? contextName,
  }) async {
    return await _dataSource.sendMessage(
      roomId: roomId,
      message: message,
      contextId: contextId,
      contextName: contextName,
    );
  }

  Future<void> markAsRead(String roomId, {String? contextId}) async {
    return await _dataSource.markAsRead(roomId, contextId: contextId);
  }

  Stream<int> getUnreadCountStream({String? contextId}) {
    return _dataSource.getUnreadCountStream(contextId: contextId);
  }
}
