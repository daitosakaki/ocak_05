import 'package:super_app/features/social/domain/entities/attachment_entity.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/data/models/attachment_model.dart';
import 'package:super_app/features/social/data/models/post_stats_model.dart';
import 'package:super_app/features/user/data/models/user_model.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.author,
    super.text,
    required super.createdAt,
    required super.attachments,
    required super.stats,
    required super.replyPolicy,
    required super.visibility,
    super.hashtags,
    super.mentions,
    super.isEdited,
    super.myVote,
    super.isReposted,
    super.replyToId,
    super.repostOfId,
    super.isBookmarked,
    super.replies,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['_id']?.toString() ?? '',
      author: (json['author'] is Map<String, dynamic>)
          ? UserModel.fromJson(json['author'])
          : UserModel.fromId(json['author']?.toString() ?? ''),
      text: json['text'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => AttachmentModel.fromJson(e))
          .toList() ??
          [],
      stats: PostStatsModel.fromJson(json['stats'] ?? {}),
      replyPolicy: json['replyPolicy'] ?? 'everyone',
      visibility: json['visibility'] ?? 'public',
      hashtags: (json['hashtags'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
      mentions: (json['mentions'] as List<dynamic>?)
          ?.map((e) => UserModel.fromJson(e))
          .toList(),
      isEdited: json['isEdited'] ?? false,
      myVote: json['myVote'] as String?,
      isReposted: json['isReposted'] ?? false,
      replyToId: json['replyTo']?.toString(),
      repostOfId: json['repostOf']?.toString(),
      isBookmarked: json['isBookmarked'] ?? false,
      replies: (json['replies'] as List<dynamic>?)
          ?.map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'author': (author as UserModel).toJson(),
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'attachments': attachments.map((e) => (e as AttachmentModel).toJson()).toList(),
      'stats': (stats as PostStatsModel).toJson(),
      'replyPolicy': replyPolicy,
      'visibility': visibility,
      'hashtags': hashtags,
      'mentions': mentions?.map((e) => (e as UserModel).toJson()).toList(),
      'isEdited': isEdited,
      'myVote': myVote,
      'isReposted': isReposted,
      'replyTo': replyToId,
      'repostOf': repostOfId,
      'isBookmarked': isBookmarked,
      'replies': replies.map((e) => (e as PostModel).toJson()).toList(),
    };
  }

  @override
  PostModel copyWith({
    String? id,
    UserEntity? author,
    String? text,
    DateTime? createdAt,
    List<AttachmentEntity>? attachments,
    PostStatsEntity? stats,
    String? replyPolicy,
    String? visibility,
    List<String>? hashtags,
    List<UserEntity>? mentions,
    bool? isEdited,
    String? myVote,
    bool forceNullMyVote = false,
    bool? isReposted,
    String? replyToId,
    String? repostOfId,
    bool? isBookmarked,
    List<PostEntity>? replies,
  }) {
    return PostModel(
      id: id ?? this.id,
      author: author ?? this.author,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      attachments: attachments ?? this.attachments,
      stats: stats ?? this.stats,
      replyPolicy: replyPolicy ?? this.replyPolicy,
      visibility: visibility ?? this.visibility,
      hashtags: hashtags ?? this.hashtags,
      mentions: mentions ?? this.mentions,
      isEdited: isEdited ?? this.isEdited,
      myVote: forceNullMyVote ? null : (myVote ?? this.myVote),
      isReposted: isReposted ?? this.isReposted,
      replyToId: replyToId ?? this.replyToId,
      repostOfId: repostOfId ?? this.repostOfId,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      replies: replies ?? this.replies,
    );
  }
}