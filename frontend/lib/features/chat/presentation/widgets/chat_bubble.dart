import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/features/chat/data/models/message_model.dart';

class ChatBubble extends StatelessWidget {
  final Widget content;
  final DateTime time;
  final bool isMe;
  final VoidCallback? onLongPress;
  final bool showShadow;
  final bool isGroupHeader;

  // 1. Standart Constructor: Tek bir mesaj modeli alır ve Text widget oluşturur
  ChatBubble({
    super.key,
    required MessageModel message,
    required this.isMe,
    this.onLongPress,
    this.showShadow = false,
    this.isGroupHeader = false,
  }) : time = message.createdAt,
       content = Text(message.content);

  // 2. Custom Content Constructor: Grup görünümü gibi özel Widget içeriği alır
  const ChatBubble.customContent({
    super.key,
    required this.content,
    required this.time,
    required this.isMe,
    this.onLongPress,
    this.showShadow = false,
    this.isGroupHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            left: isMe ? 48 : 0,
            right: isMe ? 0 : 48,
          ),
          child: Container(
            // Dış kenar boşlukları
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: _buildDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. İçerik (Metin veya Metin Listesi)
                content,

                const SizedBox(height: 2),

                // 2. Metadata (Saat, Tikler, Grup İkonu)
                _buildMetadata(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Balonun stil (renk, border, gölge) ayarları
  BoxDecoration _buildDecoration() {
    return BoxDecoration(
      color: isMe ? AppColors.primaryWithTransparency : AppColors.subtitleGrey.withAlpha(20),
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
        bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(0),
        bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
      ),
      boxShadow: showShadow
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.05),
                offset: const Offset(0, 1),
                blurRadius: 1,
              ),
            ]
          : null,
    );
  }

  // Saat ve ikonların olduğu alt satır
  Widget _buildMetadata() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Eğer grup başlığıysa (kapalıysa) aşağı ok ikonu göster
        if (isGroupHeader) ...[
          Icon(Icons.expand_more),
          const SizedBox(width: 4),
        ],

        // Saat Bilgisi
        Text(
          "${time.hour}:${time.minute.toString().padLeft(2, '0')}",
          style: TextStyle(fontSize: 10),
        ),

        // Okundu/Gönderildi tiki (Sadece kendi mesajlarımızda)
        if (isMe) ...[
          const SizedBox(width: 4),
          const Icon(Icons.done_all, size: 14, color: AppColors.subtitleGrey),
        ],
      ],
    );
  }
}
