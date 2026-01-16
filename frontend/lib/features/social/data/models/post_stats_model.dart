import 'package:super_app/features/social/domain/entities/post_entity.dart';

class PostStatsModel extends PostStatsEntity {
  const PostStatsModel({
    required super.viewsCount,
    required super.likesCount,
    required super.dislikesCount,
    required super.repliesCount,
    required super.repostsCount,
    required super.bookmarksCount,
  });

  factory PostStatsModel.fromJson(Map<String, dynamic> json) {
    return PostStatsModel(
      viewsCount: json['viewsCount'] ?? 0,
      likesCount: json['likesCount'] ?? 0,
      dislikesCount: json['dislikesCount'] ?? 0,
      repliesCount: json['repliesCount'] ?? 0,
      repostsCount: json['repostsCount'] ?? 0,
      bookmarksCount: json['bookmarksCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'viewsCount': viewsCount,
      'likesCount': likesCount,
      'dislikesCount': dislikesCount,
      'repliesCount': repliesCount,
      'repostsCount': repostsCount,
      'bookmarksCount': bookmarksCount,
    };
  }
}