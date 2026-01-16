import 'dart:io';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/features/social/data/datasources/post_remote_datasource.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/entities/trending_topic_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;

  PostRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<PostEntity>> getFeed({required int page, required int limit}) async {
    try {
      return await remoteDataSource.getFeed(page: page, limit: limit);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PostEntity> createPost({required String content, List<File>? files, bool isVideo = false, String? pollQuestion, List<String>? pollOptions, int? pollDuration}) async {
    return await remoteDataSource.createPost(content: content, files: files, isVideo: isVideo, pollQuestion: pollQuestion, pollOptions: pollOptions, pollDuration: pollDuration);
  }

  @override
  Future<void> deletePost(String postId) async {
    await remoteDataSource.deletePost(postId);
  }

  @override
  Future<PostEntity> getPostById(String postId) async {
    return await remoteDataSource.getPostById(postId);
  }

  @override
  Future<List<PostEntity>> getPostReplies({required String postId, required int page, required int limit}) async {
    return await remoteDataSource.getPostReplies(postId: postId, page: page, limit: limit);
  }

  @override
  Future<List<TrendingTopicEntity>> getTrendingHashtags() async {
    return await remoteDataSource.getTrendingHashtags();
  }

  @override
  Future<void> logPostView(String postId) async {
    await remoteDataSource.logPostView(postId);
  }

  @override
  Future<PostEntity> replyToPost(String postId, String content) async {
    return await remoteDataSource.replyToPost(postId, content);
  }

  @override
  Future<PostInteractionUpdate> repostPost(String postId, String? quoteText) async {
    return await remoteDataSource.repostPost(postId, quoteText);
  }

  @override
  Future<List<PostEntity>> searchPosts({required String query, required int page, required int limit}) async {
    return await remoteDataSource.searchPosts(query: query, page: page, limit: limit);
  }

  @override
  Future<PostInteractionUpdate> toggleVote(String postId, String type) async {
    return await remoteDataSource.toggleVote(postId, type);
  }

  @override
  Future<PostInteractionUpdate> votePoll(String postId, String optionId) async {
    return await remoteDataSource.votePoll(postId, optionId);
  }

  @override
  Future<List<PostEntity>> getUserPosts({required String userId, required int page, required int limit}) async {
    return await remoteDataSource.getUserPosts(userId: userId, page: page, limit: limit);
  }

  @override
  Future<List<PostEntity>> getPostThread(String postId) async {
    try {
      final postModels = await remoteDataSource.getPostThread(postId);

      return postModels;
    } catch (e) {
      rethrow;
    }
  }
}
