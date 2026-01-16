// VoteEntity'den türer.

import '../../domain/entities/vote_entity.dart';

class VoteModel extends VoteEntity {
  const VoteModel({
    required super.id,
    required super.userId,
    required super.postId,
    required super.type,
    required super.createdAt,
  });

  factory VoteModel.fromJson(Map<String, dynamic> json) {
    return VoteModel(
      id: json['_id'] as String, // MongoDB _id
      userId: json['user'] as String,
      postId: json['post'] as String,
      type: (json['type'] as String) == 'like' ? VoteType.like : VoteType.dislike,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user': userId,
      'post': postId,
      'type': type == VoteType.like ? 'like' : 'dislike',
      'createdAt': createdAt.toIso8601String(),
    };
  }
}