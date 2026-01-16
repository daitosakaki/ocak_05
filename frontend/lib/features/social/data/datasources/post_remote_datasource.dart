import 'dart:io';
import 'package:dio/dio.dart';
import 'package:super_app/core/constants/api_constants.dart';
import 'package:super_app/features/social/data/models/post_interaction_update_model.dart';
import 'package:super_app/features/social/data/models/post_model.dart';
import 'package:super_app/features/social/data/models/trending_topic_model.dart';

abstract class PostRemoteDataSource {
  // Feed ve Listeleme
  Future<List<PostModel>> getFeed({required int page, required int limit});

  Future<List<PostModel>> getPostThread(String postId);

  Future<List<PostModel>> getUserPosts({required String userId, required int page, required int limit});

  // Tekil Post İşlemleri
  Future<PostModel> getPostById(String postId);

  Future<PostModel> createPost({required String content, List<File>? files, bool isVideo, String? pollQuestion, List<String>? pollOptions, int? pollDuration});

  Future<void> deletePost(String postId);

  Future<PostInteractionUpdateModel> repostPost(String postId, String? quoteText);

  Future<PostInteractionUpdateModel> toggleVote(String postId, String type);

  Future<PostInteractionUpdateModel> votePoll(String postId, String optionId);

  Future<PostModel> replyToPost(String postId, String content);

  Future<void> logPostView(String postId);

  Future<List<PostModel>> searchPosts({required String query, required int page, required int limit});

  Future<List<TrendingTopicModel>> getTrendingHashtags();

  Future<List<PostModel>> getPostReplies({required String postId, required int page, required int limit});
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final Dio dio;

  PostRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<PostModel>> getFeed({required int page, required int limit}) async {
    final response = await dio.get('/posts/feed', queryParameters: {'page': page, 'limit': limit});
    final List data = response.data['data'] ?? [];
    return data.map((e) => PostModel.fromJson(e)).toList();
  }

  @override
  Future<PostModel> createPost({required String content, List<File>? files, bool isVideo = false, String? pollQuestion, List<String>? pollOptions, int? pollDuration}) async {
    final formData = FormData.fromMap({'text': content, if (pollQuestion != null) 'pollQuestion': pollQuestion, if (pollDuration != null) 'pollDuration': pollDuration.toString()});
    // 2. Anket Seçenekleri
    // Not: Backend "pollOptions" olarak array mi yoksa JSON string mi bekliyor?
    // Genellikle FormData'da array şöyle gönderilir:
    if (pollOptions != null) {
      for (var option in pollOptions) {
        // Eğer backend array destekliyorsa bu doğru:
        formData.fields.add(MapEntry('pollOptions[]', option));

        // Eğer backend JSON String bekliyorsa (önceki konuşmamızda JSON parse vardı):
        // formData.fields.add(MapEntry('pollOptions', jsonEncode(pollOptions)));
        // Hangi yöntemi kullandığından emin değilsen mevcut kodunu (döngülü olanı) koru, çalışmazsa jsonEncode denersin.
      }
    }

    // Dosyalar varsa ekle
    if (files != null && files.isNotEmpty) {
      for (var file in files) {
        formData.files.add(
          MapEntry(
            'attachments',
            // Backend 'attachments' array'i bekliyor olabilir, middleware kontrol edilmeli
            await MultipartFile.fromFile(file.path),
          ),
        );
      }
    }

    final response = await dio.post('/posts', data: formData);
    return PostModel.fromJson(response.data['data']);
  }

  @override
  Future<PostModel> getPostById(String postId) async {
    // Backend bu istekte 'replies' alanını da döndürüyor
    final response = await dio.get('${ApiConstants.postsBase}/$postId');
    return PostModel.fromJson(response.data['data']);
  }

  @override
  Future<List<PostModel>> getUserPosts({required String userId, required int page, required int limit}) async {
    final response = await dio.get(
      '/posts/user/$userId', // Backend route: /posts/user/:userId
      queryParameters: {'page': page, 'limit': limit},
    );
    final List data = response.data['data'] ?? [];
    return data.map((e) => PostModel.fromJson(e)).toList();
  }

  @override
  Future<PostInteractionUpdateModel> toggleVote(String postId, String type) async {
    final response = await dio.post('${ApiConstants.postsBase}/$postId${ApiConstants.postVoteSuffix}', data: {'type': type});
    // Backend: { success: true, stats: {...}, myVote: 'like' }
    return PostInteractionUpdateModel.fromJson(response.data);
  }

  @override
  Future<PostModel> replyToPost(String postId, String content) async {
    final response = await dio.post('${ApiConstants.postsBase}/$postId${ApiConstants.postReplySuffix}', data: {'text': content});
    return PostModel.fromJson(response.data['data']);
  }

  @override
  Future<PostInteractionUpdateModel> repostPost(String postId, String? quoteText) async {
    final response = await dio.post('${ApiConstants.postsBase}/$postId${ApiConstants.postRepostSuffix}', data: quoteText != null ? {'text': quoteText} : {});
    // Backend: { success: true, stats: {...}, isReposted: true }
    return PostInteractionUpdateModel.fromJson(response.data);
  }

  @override
  Future<void> deletePost(String postId) async {
    await dio.delete('${ApiConstants.postsBase}/$postId');
  }

  @override
  Future<void> logPostView(String postId) async {
    await dio.post('${ApiConstants.postsBase}/$postId/view', data: {'source': 'app'});
  }

  @override
  Future<List<PostModel>> searchPosts({required String query, required int page, required int limit}) async {
    final response = await dio.get(ApiConstants.postsSearch, queryParameters: {'query': query, 'page': page, 'limit': limit});
    final List data = response.data['data'] ?? [];
    return data.map((e) => PostModel.fromJson(e)).toList();
  }

  @override
  Future<List<TrendingTopicModel>> getTrendingHashtags() async {
    final response = await dio.get(ApiConstants.postsTrending);
    final List data = response.data['data'] ?? [];
    return data.map((e) => TrendingTopicModel.fromJson(e)).toList();
  }

  @override
  Future<List<PostModel>> getPostReplies({required String postId, required int page, required int limit}) async {
    final response = await dio.get('${ApiConstants.postsBase}/$postId${ApiConstants.postRepliesSuffix}', queryParameters: {'page': page, 'limit': limit});
    final List data = response.data['data'] ?? [];
    return data.map((e) => PostModel.fromJson(e)).toList();
  }

  @override
  Future<PostInteractionUpdateModel> votePoll(String postId, String optionId) async {
    final response = await dio.post('${ApiConstants.postsBase}/$postId${ApiConstants.postPollVoteSuffix}', data: {'optionId': optionId});
    return PostInteractionUpdateModel.fromJson(response.data);
  }

  @override
  Future<List<PostModel>> getPostThread(String postId) async {
    try {
      // Endpoint: /posts/:postId/thread
      // ApiConstants.postsBase muhtemelen '/posts' şeklindedir.
      final response = await dio.get('/posts/$postId/thread');

      final data = response.data['data'] as List<dynamic>;

      return data.map((e) => PostModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
