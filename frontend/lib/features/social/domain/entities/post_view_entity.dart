// PostView.ts için (Görüntülenme takibi).

import 'package:equatable/equatable.dart';

class PostViewEntity extends Equatable {
  final String id;
  final String userId;
  final String postId;
  final String? source; // 'feed', 'direct_link', 'profile'
  final int duration; // Saniye cinsinden
  final DateTime createdAt;

  const PostViewEntity({
    required this.id,
    required this.userId,
    required this.postId,
    this.source,
    this.duration = 0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, postId, source, duration, createdAt];
}