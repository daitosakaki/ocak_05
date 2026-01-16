import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/features/chat/presentation/bloc/chat_cubit.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/message_model.dart';
import 'package:super_app/core/storage/local_chat_storage.dart';
import '../widgets/interactive_chat_group.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;
  final String targetUserName;
  final String targetUserId;
  final String currentUserId;
  final String targetUserPublicKey;

  const ChatPage({
    super.key,
    required this.conversationId,
    required this.targetUserName,
    required this.targetUserId,
    required this.currentUserId,
    required this.targetUserPublicKey,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        repository: sl<ChatRemoteDataSource>(),
        localStorage: sl<LocalChatStorage>(),
        currentUserId: widget.currentUserId,
        conversationId: widget.conversationId,
        targetUserPublicKey: widget.targetUserPublicKey,
        targetUserId: widget.targetUserId,
      ),

      child: Builder(
        builder: (context) {
          return SafeArea(
            top: false,
            bottom: true,
            child: Scaffold(
              appBar: AppBar(title: Text(widget.targetUserName)),
              body: Column(
                children: [
                  Expanded(
                    child: BlocBuilder<ChatCubit, ChatState>(
                      builder: (context, state) {
                        if (state is ChatLoading) {
                          return AppIndicator();
                        } else if (state is ChatLoaded) {
                          if (state.messages.isEmpty) {
                            return const Center(child: Text("Henüz mesaj yok."));
                          }

                          final groupedMessages = _groupMessages(state.messages);

                          return ListView.builder(
                            padding: EdgeInsets.zero,
                            reverse: false,
                            itemCount: groupedMessages.length,
                            itemBuilder: (context, index) {
                              final group = groupedMessages[index];
                              if (group.isEmpty) return const SizedBox();

                              return InteractiveChatGroup(messages: group, isMe: group.first.isMe, onMessageLongPress: (msg) => _showMessageOptions(context, msg));
                            },
                          );
                        } else if (state is ChatError) {
                          return Center(child: Text(state.message));
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  // 2. ÇÖZÜM DEVAMI: Doğru context'i fonksiyona gönderiyoruz
                  _buildInputArea(context),

                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<List<MessageModel>> _groupMessages(List<MessageModel> messages) {
    if (messages.isEmpty) return [];
    List<List<MessageModel>> groups = [];
    List<MessageModel> currentGroup = [];
    for (var i = 0; i < messages.length; i++) {
      final msg = messages[i];
      if (currentGroup.isEmpty) {
        currentGroup.add(msg);
      } else {
        final prevMsg = currentGroup.last;
        final isSameUser = msg.senderId == prevMsg.senderId;
        final timeDifference = prevMsg.createdAt.difference(msg.createdAt).inMinutes.abs() < 2;
        if (isSameUser && timeDifference) {
          currentGroup.add(msg);
        } else {
          groups.add(List.from(currentGroup.reversed));
          currentGroup = [msg];
        }
      }
    }
    if (currentGroup.isNotEmpty) {
      groups.add(List.from(currentGroup.reversed));
    }
    return groups;
  }

  void _showMessageOptions(BuildContext context, MessageModel msg) {
    final cubit = context.read<ChatCubit>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.copy),
                title: const Text('Kopyala'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: msg.content));
                  Navigator.pop(ctx);
                  ToastService.showWarning("Metin kopyalandı");
                },
              ),
              // ... Diğer seçenekler ...
              if (msg.isMe)
                ListTile(
                  leading: Icon(AppIcons.delete, color: Colors.red),
                  title: const Text('Sil', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(ctx);
                    cubit.deleteMessageLocally(msg.id);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputArea(BuildContext context) {
    final state = context.watch<ChatCubit>().state;
    final bool isLoading = state is ChatLoading;

    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _textController,
        builder: (context, value, child) {
          final isTextEmpty = value.text.trim().isEmpty;

          return TextField(
            autofocus: false,
            controller: _textController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Fikrini belirt...",
              hintStyle: TextStyle(color: AppColors.subtitleGrey),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              suffixIcon: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(width: 20, height: 20, child: AppIndicator()),
                    )
                  : IconButton(
                      icon: Icon(AppIcons.send, color: isTextEmpty ? AppColors.subtitleGrey : AppColors.primary),
                      onPressed: isTextEmpty
                          ? null
                          : () {
                              final text = value.text.trim();
                              if (text.isNotEmpty) {
                                context.read<ChatCubit>().sendMessage(text);
                                _textController.clear();
                              }
                            },
                    ),
            ),
          );
        },
      ),
    );
  }
}
