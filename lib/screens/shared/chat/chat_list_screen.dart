import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/shared/chat/chat_repository.dart';
import 'package:second_story/services/shared/chat/model/chat_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ChatListScreen extends StatefulWidget {
  final String? contextId;

  final String? contextName;

  const ChatListScreen({
    super.key,
    this.contextId,
    this.contextName,
  });

  @override
  State<ChatListScreen> createState() => ChatListScreenState();
}

class ChatListScreenState extends State<ChatListScreen> {
  List<ChatRoomModel> chatRooms = [];
  bool isLoading = true;
  String? errorMessage;

  String get _effectiveContextId =>
      widget.contextId ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    loadChatRooms();
  }

  Future<void> loadChatRooms() async {
    setState(() => isLoading = true);

    try {
      final chatRepo = locator<ChatRepository>();
      final result = await chatRepo.getChatRooms(
        contextId: widget.contextId,
      );
      result.fold(
        (error) => setState(() {
          errorMessage = error.message;
          isLoading = false;
        }),
        (rooms) => setState(() {
          chatRooms = rooms;
          isLoading = false;
        }),
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal memuat daftar chat';
        isLoading = false;
      });
    }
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
          automaticallyImplyLeading: false,
          title: Text('Chat', style: TextStyles.dark18Semibold),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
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
            const SizedBox(height: AppSpacing.m),
            TextButton(
              onPressed: loadChatRooms,
              child: Text('Coba Lagi', style: TextStyles.primary14Semibold),
            ),
          ],
        ),
      );
    }

    if (chatRooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: AppColors.colorGrey.withOpacity(0.3)),
            const SizedBox(height: AppSpacing.m),
            Text('Belum ada chat', style: TextStyles.grey16Regular),
            const SizedBox(height: AppSpacing.s),
            Text('Mulai chat dari halaman detail buku\natau detail pesanan', style: TextStyles.grey14Regular, textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadChatRooms,
      child: ListView.builder(
        itemCount: chatRooms.length,
        itemBuilder: (context, index) => _buildChatRoomItem(chatRooms[index]),
      ),
    );
  }

  Widget _buildChatRoomItem(ChatRoomModel room) {
    final contextId = _effectiveContextId;
    final otherName = room.otherUserName(contextId);
    final otherAvatar = room.otherUserAvatar(contextId);
    final unread = room.unreadCountFor(contextId);

    return InkWell(
      onTap: () async {
        await Get.toNamed(AppRoutes.chatRoom, arguments: {
          'roomId': room.id,
          'otherUserName': otherName,
          'contextId': widget.contextId,
          'contextName': widget.contextName,
        });
        loadChatRooms();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.m,
        ),
        decoration: const BoxDecoration(
          color: AppColors.colorWhite,
          border: Border(
            bottom: BorderSide(color: AppColors.colorLightGrey, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
              backgroundImage: otherAvatar != null ? NetworkImage(otherAvatar) : null,
              child: otherAvatar == null
                  ? Text(
                      otherName.isNotEmpty ? otherName[0].toUpperCase() : '?',
                      style: TextStyles.primary16Semibold,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          otherName,
                          style: unread > 0 ? TextStyles.dark14Semibold : TextStyles.dark14Regular,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (room.lastMessageAt != null)
                        Text(
                          _formatChatTime(room.lastMessageAt!),
                          style: unread > 0
                              ? TextStyles.primary12Semibold
                              : TextStyles.grey12Regular,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.lastMessage ?? 'Belum ada pesan',
                          style: unread > 0 ? TextStyles.dark12SemiBold : TextStyles.grey12Regular,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (unread > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.colorPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            unread > 99 ? '99+' : unread.toString(),
                            style: TextStyles.white10Regular,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatChatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inDays == 0) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Kemarin';
    } else if (diff.inDays < 7) {
      final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      return days[dateTime.weekday - 1];
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
