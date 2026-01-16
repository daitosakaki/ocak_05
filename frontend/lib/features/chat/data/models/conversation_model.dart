import 'package:super_app/features/chat/data/models/message_model.dart';

class ConversationModel {
  final String id;
  final String targetUserId;
  final String targetUserName;
  final String targetUserProfileImage;
  final String targetUserPublicKey; // <-- EKLENDİ
  final MessageModel? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUserProfileImage,
    required this.targetUserPublicKey, // <-- EKLENDİ
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    var participants = json['participants'] as List;

    // Hedef kullanıcıyı bul
    var targetParticipant = participants.firstWhere(
          (p) => (p['user'] is Map ? p['user']['_id'] : p['user']) != currentUserId,
      orElse: () => participants.first,
    );

    var targetUser = targetParticipant['user'] is Map ? targetParticipant['user'] : {};

    var myParticipantInfo = participants.firstWhere(
          (p) => (p['user'] is Map ? p['user']['_id'] : p['user']) == currentUserId,
      orElse: () => {'unreadCount': 0},
    );

    return ConversationModel(
      id: json['_id'],
      targetUserId: targetUser['_id'] ?? '',
      targetUserName: targetUser['username'] ?? 'Unknown',
      targetUserProfileImage: targetUser['profileImage'] ?? '',
      targetUserPublicKey: targetUser['publicKey'] ?? '', // <-- EKLENDİ
      unreadCount: myParticipantInfo['unreadCount'] ?? 0,
      updatedAt: DateTime.tryParse(json['updatedAt']) ?? DateTime.now(),
      lastMessage: json['lastMessage'] != null
          ? MessageModel.fromJson({
        ...json['lastMessage'],
        'conversationId': json['_id']
      }, currentUserId)
          : null,
    );
  }

  // LastMessage'ı güncellemek için copyWith
  ConversationModel copyWith({MessageModel? lastMessage}) {
    return ConversationModel(
      id: id,
      targetUserId: targetUserId,
      targetUserName: targetUserName,
      targetUserProfileImage: targetUserProfileImage,
      targetUserPublicKey: targetUserPublicKey,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount,
      updatedAt: updatedAt,
    );
  }
}