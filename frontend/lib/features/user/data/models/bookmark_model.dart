import 'package:super_app/features/social/data/models/post_model.dart';
import 'package:super_app/features/user/domain/entities/bookmark_entity.dart';

class BookmarkModel extends BookmarkEntity {
  const BookmarkModel({
    required super.id,
    required super.post,
    required super.createdAt,
  });

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    return BookmarkModel(
      id: json['_id'] ?? '',

      // PostModel'i güvenli şekilde parse et
      post: PostModel.fromJson(json['post'] ?? {}),

      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      // Artık PostModel.toJson() methodu erişilebilir durumda
      'post': (post as PostModel).toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}