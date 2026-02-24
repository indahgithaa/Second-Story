import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/shared/chat/chat_repository.dart';
import 'package:second_story/services/shared/chat/model/chat_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatRepository _chatRepo = locator<ChatRepository>();

  String? roomId;
  String otherUserName = 'Chat';
  String? otherUserId;
  List<ChatMessageModel> messages = [];
  StreamSubscription<List<ChatMessageModel>>? _messagesSub;
  bool isLoading = true;
  String? errorMessage;
  String? _contextId;
  String? _contextName;

  String get currentUserId =>
      _contextId ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<void> _initChat() async {
    final args = Get.arguments;

    if (args is Map) {
      roomId = args['roomId'] as String?;
      otherUserName = args['otherUserName'] as String? ?? 'Chat';
      otherUserId = args['otherUserId'] as String?;
      _contextId = args['contextId'] as String?;
      _contextName = args['contextName'] as String?;
    }

    if (roomId != null) {
      _listenToMessages(roomId!);
      _chatRepo.markAsRead(roomId!, contextId: _contextId);
    } else if (otherUserId != null) {
      final result = await _chatRepo.getOrCreateChatRoom(
        otherUserId: otherUserId!,
        otherUserName: otherUserName,
        contextId: _contextId,
        contextName: _contextName,
      );
      result.fold(
        (error) => setState(() {
          errorMessage = error.message;
          isLoading = false;
        }),
        (room) {
          roomId = room.id;
          _listenToMessages(room.id);
          _chatRepo.markAsRead(room.id, contextId: _contextId);
        },
      );
    } else {
      setState(() {
        errorMessage = 'Data chat tidak valid';
        isLoading = false;
      });
    }
  }

  void _listenToMessages(String roomId) {
    _messagesSub = _chatRepo.getMessagesStream(roomId).listen(
      (msgs) {
        setState(() {
          messages = msgs;
          isLoading = false;
        });
        _scrollToBottom();
        _chatRepo.markAsRead(roomId, contextId: _contextId);
      },
      onError: (error) {
        setState(() {
          errorMessage = 'Gagal memuat pesan';
          isLoading = false;
        });
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || roomId == null) return;

    _messageController.clear();
    await _chatRepo.sendMessage(
      roomId: roomId!,
      message: text,
      contextId: _contextId,
      contextName: _contextName,
    );
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text(otherUserName, style: TextStyles.dark18Semibold),
        ),
        body: Column(
          children: [
            Expanded(child: _buildMessagesList()),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
            const SizedBox(height: AppSpacing.m),
            Text(errorMessage!, style: TextStyles.grey14Regular),
          ],
        ),
      );
    }

    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.colorGrey.withOpacity(0.3)),
            const SizedBox(height: AppSpacing.m),
            Text('Mulai percakapan', style: TextStyles.grey14Regular),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isMe = msg.senderId == currentUserId;
        final showDate = index == 0 ||
            !_isSameDay(messages[index - 1].createdAt, msg.createdAt);

        return Column(
          children: [
            if (showDate) _buildDateSeparator(msg.createdAt),
            _buildMessageBubble(msg, isMe),
          ],
        );
      },
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.colorLightGrey.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Text(
            _formatDateOnly(date),
            style: TextStyles.grey12Regular,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.s),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppColors.colorPrimary : AppColors.colorWhite,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadius.large),
            topRight: const Radius.circular(AppRadius.large),
            bottomLeft: isMe ? const Radius.circular(AppRadius.large) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(AppRadius.large),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.message,
              style: isMe ? TextStyles.white14Regular : TextStyles.dark14Regular,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _formatTime(msg.createdAt),
              style: TextStyle(
                fontSize: FontSize.s10,
                color: isMe
                    ? AppColors.colorWhite.withOpacity(0.7)
                    : AppColors.colorGrey,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.m,
        right: AppSpacing.s,
        top: AppSpacing.s,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.s,
      ),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan...',
                  hintStyle: TextStyles.grey14Regular,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 4,
                minLines: 1,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Material(
            color: AppColors.colorPrimary,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: _sendMessage,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: const Icon(Icons.send, color: AppColors.colorWhite, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateOnly(DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;

    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return '${date.day}/${date.month}/${date.year}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
