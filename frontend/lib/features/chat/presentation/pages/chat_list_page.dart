import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/features/chat/presentation/bloc/chat_list_cubit.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/conversation_model.dart'; // Model eklendi
import 'chat_page.dart';

class ChatListPage extends StatelessWidget {
  final String currentUserId;

  const ChatListPage({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatListCubit(repository: sl<ChatRemoteDataSource>(), currentUserId: currentUserId),
      child: Scaffold(
        appBar: AppBar(title: const Text("Sohbetler")),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(onPressed: () => _showNewChatDialog(context), heroTag: 'chat_list_fab', child: const Icon(AppIcons.messages)),
        ),
        body: BlocBuilder<ChatListCubit, ChatListState>(
          builder: (context, state) {
            if (state is ChatListLoading) {
              return AppIndicator();
            } else if (state is ChatListLoaded) {
              if (state.conversations.isEmpty) {
                return _buildEmptyView();
              }
              return RefreshIndicator(
                onRefresh: () => context.read<ChatListCubit>().loadConversations(),
                child: ListView.separated(
                  itemCount: state.conversations.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (ctx, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final conversation = state.conversations[index];
                    return _buildConversationTile(context, conversation);
                  },
                ),
              );
            } else if (state is ChatListError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildConversationTile(BuildContext context, ConversationModel conversation) {
    String lastMessageText = conversation.lastMessage?.content ?? "Mesaj yok";
    if (conversation.lastMessage?.type == 'image') {
      lastMessageText = "📷 Fotoğraf";
    }

    final bool isUnread = conversation.unreadCount > 0;

    return ListTile(
      contentPadding: EdgeInsets.only(right: 8),
      leading: CircleAvatar(
        radius: 32,
        backgroundImage: conversation.targetUserProfileImage.isNotEmpty ? NetworkImage(conversation.targetUserProfileImage) : null,
        child: conversation.targetUserProfileImage.isEmpty ? Text(conversation.targetUserName[0].toUpperCase(), style: Theme.of(context).textTheme.titleMedium) : null,
      ),
      title: Text(conversation.targetUserName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500)),
      subtitle: Text(
        lastMessageText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: isUnread
            ? Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w700) // Okunmamış: Sadece kalınlaştır, rengi tema halletsin (Otomatik Siyah/Beyaz olur)
            : Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey),
      ),
      trailing: (conversation.unreadCount > 0)
          ? Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Text(
                "${conversation.unreadCount}",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : Text("${conversation.updatedAt.hour}:${conversation.updatedAt.minute.toString().padLeft(2, '0')}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
      onTap: () {
        Navigator.of(context, rootNavigator: true)
            .push(
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  conversationId: conversation.id,
                  targetUserId: conversation.targetUserId,
                  targetUserName: conversation.targetUserName,
                  targetUserPublicKey: conversation.targetUserPublicKey,
                  currentUserId: currentUserId,
                ),
              ),
            )
            .then((_) {
              context.read<ChatListCubit>().loadConversations();
            });
      },
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text("Henüz sohbetin yok."),
          const SizedBox(height: 8),
          const Text("Sağ alttaki butona basarak yeni bir sohbet başlat!"),
        ],
      ),
    );
  }

  void _showNewChatDialog(BuildContext context) {
    final TextEditingController userIdController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Yeni Sohbet"),
        content: TextField(
          controller: userIdController,
          decoration: const InputDecoration(hintText: "Kullanıcı ID'si Girin", border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () async {
              final targetId = userIdController.text.trim();
              if (targetId.isNotEmpty) {
                Navigator.pop(dialogContext);

                final cubit = context.read<ChatListCubit>();
                final conversation = await cubit.createChat(targetId);

                if (!context.mounted) return;

                if (conversation != null) {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (_) => ChatPage(
                        conversationId: conversation.id,
                        targetUserId: targetId,
                        targetUserName: conversation.targetUserName,
                        targetUserPublicKey: conversation.targetUserPublicKey,
                        currentUserId: currentUserId,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sohbet oluşturulamadı. ID'yi kontrol edin.")));
                }
              }
            },
            child: const Text("Başlat"),
          ),
        ],
      ),
    );
  }
}
