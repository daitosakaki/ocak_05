import 'package:equatable/equatable.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'attachment_entity.dart';

class PostEntity extends Equatable {
  final String id;
  final UserEntity author;
  final String? text;
  final DateTime createdAt;
  final List<AttachmentEntity> attachments;
  final PostStatsEntity stats;

  final String replyPolicy;
  final String visibility;

  final List<String>? hashtags;
  final List<UserEntity>? mentions;
  final bool isEdited;

  final String? myVote;
  final bool isReposted;

  final String? replyToId;
  final String? repostOfId;

  final bool isBookmarked;

  final List<PostEntity> replies;

  const PostEntity({
    required this.id,
    required this.author,
    this.text,
    required this.createdAt,
    required this.attachments,
    required this.stats,
    required this.replyPolicy,
    required this.visibility,
    this.hashtags,
    this.mentions,
    this.isEdited = false,
    this.myVote,
    this.isReposted = false,
    this.replyToId,
    this.repostOfId,
    this.isBookmarked = false,
    this.replies = const [],
  });

  PostEntity copyWith({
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
    bool? isReposted,
    String? replyToId,
    String? repostOfId,
    bool? isBookmarked,
    List<PostEntity>? replies,
    bool forceNullMyVote = false,
  }) {
    return PostEntity(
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
  @override
  List<Object?> get props => [
    id,
    author,
    text,
    createdAt,
    attachments,
    stats,
    replyPolicy,
    visibility,
    hashtags,
    mentions,
    isEdited,
    myVote,
    isReposted,
    replyToId,
    repostOfId,
    isBookmarked,
    replies, // Props'a eklendi
  ];
}

class PostStatsEntity extends Equatable {
  final int viewsCount;
  final int likesCount;
  final int dislikesCount;
  final int repliesCount;
  final int repostsCount;
  final int bookmarksCount;

  const PostStatsEntity({
    required this.viewsCount,
    required this.likesCount,
    required this.dislikesCount,
    required this.repliesCount,
    required this.repostsCount,
    required this.bookmarksCount,
  });

  PostStatsEntity copyWith({
    int? viewsCount,
    int? likesCount,
    int? dislikesCount,
    int? repliesCount,
    int? repostsCount,
    int? bookmarksCount,
  }) {
    return PostStatsEntity(
      viewsCount: viewsCount ?? this.viewsCount,
      likesCount: likesCount ?? this.likesCount,
      dislikesCount: dislikesCount ?? this.dislikesCount,
      repliesCount: repliesCount ?? this.repliesCount,
      repostsCount: repostsCount ?? this.repostsCount,
      bookmarksCount: bookmarksCount ?? this.bookmarksCount,
    );
  }

  @override
  List<Object?> get props => [
    viewsCount,
    likesCount,
    dislikesCount,
    repliesCount,
    repostsCount,
    bookmarksCount,
  ];
}