import 'package:flutter/material.dart';
import 'package:super_app/features/chat/presentation/widgets/chat_bubble.dart';
import '../../data/models/message_model.dart';

// =============================================================================
// ANA WIDGET: INTERACTIVE CHAT GROUP
// Sorumluluğu: Sadece gruplama mantığını (açılma/kapanma) yönetmek.
// =============================================================================
class InteractiveChatGroup extends StatefulWidget {
  final List<MessageModel> messages;
  final bool isMe;
  final Function(MessageModel) onMessageLongPress;

  const InteractiveChatGroup({
    super.key,
    required this.messages,
    required this.isMe,
    required this.onMessageLongPress,
  });

  @override
  State<InteractiveChatGroup> createState() => _InteractiveChatGroupState();
}

class _InteractiveChatGroupState extends State<InteractiveChatGroup>
    with TickerProviderStateMixin {
  bool _isExpanded = false;

  void _toggleGroup() {
    if (widget.messages.length > 1) {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) return const SizedBox();

    // 1. Durum: Tek mesaj varsa standart balon göster
    if (widget.messages.length == 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: ChatBubble(
          message: widget.messages.first,
          isMe: widget.isMe,
          onLongPress: () => widget.onMessageLongPress(widget.messages.first),
          showShadow: true,
        ),
      );
    }

    // 2. Durum: Grup Mesajları (Animasyonlu)
    return GestureDetector(
      onTap: _toggleGroup,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: _isExpanded
            ? _buildExpandedView() // Açık: Alt alta sıralı balonlar
            : _buildCollapsedView(), // Kapalı: Tek özet balon
      ),
    );
  }

  // Açık Görünüm: Her mesaj için ayrı ChatBubble
  Widget _buildExpandedView() {
    return Column(
      crossAxisAlignment: widget.isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: widget.messages.map((msg) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: ChatBubble(
            message: msg,
            isMe: widget.isMe,
            onLongPress: () => widget.onMessageLongPress(msg),
            showShadow:
                false, // Grup içindeyken gölge kirliliği yapmasın diye kapalı
          ),
        );
      }).toList(),
    );
  }

  // Kapalı Görünüm: "Birleşmiş" (Merged) ChatBubble
  Widget _buildCollapsedView() {
    // Tüm mesaj metinlerini içeren özel bir içerik oluşturuyoruz
    final mergedContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.messages.map((msg) {
        bool isLast = msg == widget.messages.last;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 4),
          child: Text(msg.content),
        );
      }).toList(),
    );

    // Özel içerikle ChatBubble oluşturuyoruz
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: ChatBubble.customContent(
        content: mergedContent,
        // Text yerine Column gönderiyoruz
        time: widget.messages.last.createdAt,
        isMe: widget.isMe,
        isGroupHeader: true,
        // Grup ikonu (aşağı ok) için
        showShadow: true,
      ),
    );
  }
}
