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
    String? currentUserName,
    String? currentUserAvatar,
  }) async {
    return await _dataSource.getOrCreateChatRoom(
      otherUserId: otherUserId,
      otherUserName: otherUserName,
      otherUserAvatar: otherUserAvatar,
      currentUserName: currentUserName,
      currentUserAvatar: currentUserAvatar,
    );
  }

  Future<Either<ErrorResponse, List<ChatRoomModel>>> getChatRooms() async {
    return await _dataSource.getChatRooms();
  }

  Stream<List<ChatMessageModel>> getMessagesStream(String roomId) {
    return _dataSource.getMessagesStream(roomId);
  }

  Future<Either<ErrorResponse, ChatMessageModel>> sendMessage({
    required String roomId,
    required String message,
  }) async {
    return await _dataSource.sendMessage(roomId: roomId, message: message);
  }

  Future<void> markAsRead(String roomId) async {
    return await _dataSource.markAsRead(roomId);
  }
}
