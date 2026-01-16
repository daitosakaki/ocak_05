import 'package:equatable/equatable.dart';

/// Oylama türleri (Backend ile uyumlu string karşılıkları kullanılmalı)
enum VoteType { like, dislike }

class VoteEntity extends Equatable {
  final String id;
  final String userId;
  final String postId;
  final VoteType type;
  final DateTime createdAt;

  const VoteEntity({
    required this.id,
    required this.userId,
    required this.postId,
    required this.type,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, postId, type, createdAt];
}