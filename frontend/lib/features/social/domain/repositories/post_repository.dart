import 'dart:io';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/entities/trending_topic_entity.dart';

abstract class PostRepository {
  Future<PostEntity> createPost({required String content, List<File>? files, bool isVideo, String? pollQuestion, List<String>? pollOptions, int? pollDuration});

  Future<List<PostEntity>> getPostThread(String postId);

  Future<List<PostEntity>> getFeed({required int page, required int limit});

  Future<List<TrendingTopicEntity>> getTrendingHashtags();

  Future<PostInteractionUpdate> toggleVote(String postId, String type);

  Future<PostEntity> replyToPost(String postId, String content);

  Future<void> deletePost(String postId);

  Future<PostInteractionUpdate> repostPost(String postId, String? quoteText);

  Future<PostInteractionUpdate> votePoll(String postId, String optionId);

  Future<PostEntity> getPostById(String postId);

  Future<void> logPostView(String postId);

  Future<List<PostEntity>> searchPosts({required String query, required int page, required int limit});

  Future<List<PostEntity>> getPostReplies({required String postId, required int page, required int limit});

  Future<List<PostEntity>> getUserPosts({required String userId, required int page, required int limit});
}
