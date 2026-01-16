import 'package:equatable/equatable.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

enum NotificationType { like, comment, follow, system }

class NotificationEntity extends Equatable {
  final String id;
  final NotificationType type;
  final UserEntity fromUser; // Bildirimi oluşturan kişi
  final String? postId; // İlgili gönderi (varsa)
  final String? message; // Yorum içeriği vb.
  final bool isRead;
  final DateTime createdAt;

  const NotificationEntity({
    required this.id,
    required this.type,
    required this.fromUser,
    this.postId,
    this.message,
    required this.isRead,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, type, fromUser, postId, isRead];
}