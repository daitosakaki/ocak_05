import 'package:super_app/features/social/domain/entities/notification_entity.dart';
import 'package:super_app/features/user/data/models/user_model.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.type,
    required super.fromUser,
    super.postId,
    super.message,
    required super.isRead,
    required super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? '',
      type: _parseType(json['type']),
      fromUser: UserModel.fromJson(json['sender'] ?? json['fromUser'] ?? {}),
      postId: json['post'] is String ? json['post'] : json['post']?['_id'],
      message: json['message'],
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  static NotificationType _parseType(String? type) {
    switch (type) {
      case 'like': return NotificationType.like;
      case 'comment': return NotificationType.comment;
      case 'follow': return NotificationType.follow;
      default: return NotificationType.system;
    }
  }
}