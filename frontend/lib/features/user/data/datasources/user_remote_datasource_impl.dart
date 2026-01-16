import 'dart:io' show File;

import 'package:dio/dio.dart';
import 'package:super_app/core/constants/api_constants.dart';
import 'package:super_app/features/social/data/models/post_model.dart';
import 'package:super_app/features/user/data/datasources/user_remote_datasource.dart';
import 'package:super_app/features/user/data/models/user_model.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;

  UserRemoteDataSourceImpl({required this.dio});

  // --- Profil ---

  @override
  Future<UserModel> getMyProfile() async {
    // Genellikle AuthController altında olur: /api/auth/me
    final response = await dio.get(ApiConstants.authMe);
    final data = response.data['data'];
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> getUserProfile({required String userId}) async {
    // GET /api/users/:userId
    final response = await dio.get('/users/$userId');
    final data = response.data['data'];
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? website,
    String? username,
  }) async {
    final Map<String, dynamic> data = {};
    if (firstName != null) data['firstName'] = firstName;
    if (lastName != null) data['lastName'] = lastName;
    if (bio != null) data['bio'] = bio;
    if (website != null) data['website'] = website;
    if (username != null) data['username'] = username;

    final response = await dio.patch(ApiConstants.authUpdateProfile, data: data);
    return UserModel.fromJson(response.data['data']);
  }

  @override
  Future<UserModel> updateProfileImage({required File imageFile, required bool isHeader}) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(imageFile.path),
      'type': isHeader ? 'header' : 'avatar',
    });

    final response = await dio.patch(ApiConstants.authUpdateProfile, data: formData);
    return UserModel.fromJson(response.data['data']);
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    await dio.delete(
      ApiConstants.authDeleteAccount,
      data: {'password': password},
    );
  }

  // --- Arama ---

  @override
  Future<List<UserModel>> searchUsers({required String query}) async {
    // GET /api/users/search?query=...
    final response = await dio.get('/users/search', queryParameters: {'query': query});
    final List data = response.data['data'] ?? [];
    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  // --- Takip ---

  @override
  Future<String> toggleFollow({required String userId}) async {
    // POST /api/users/:userId/follow
    // Response: { success: true, message: '...', status: 'following' | 'requested' | 'none' }
    final response = await dio.post('/users/$userId/follow');
    return response.data['status'] as String;
  }

  @override
  Future<List<UserModel>> getFollowers({required String userId, required int page, required int limit}) async {
    // GET /api/users/:userId/followers
    final response = await dio.get(
      '/users/$userId/followers',
      queryParameters: {'page': page, 'limit': limit},
    );
    final List data = response.data['data'] ?? [];
    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  @override
  Future<List<UserModel>> getFollowings({required String userId, required int page, required int limit}) async {
    // GET /api/users/:userId/following (Backend'de 'following' tekil kullanılmış)
    final response = await dio.get(
      '/users/$userId/following',
      queryParameters: {'page': page, 'limit': limit},
    );
    final List data = response.data['data'] ?? [];
    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  // --- Takip İstekleri ---

  @override
  Future<List<dynamic>> getFollowRequests() async {
    // GET /api/users/requests
    final response = await dio.get('/users/requests');
    // { requestId, user, createdAt } yapısında döner
    return response.data['data'] ?? [];
  }

  @override
  Future<void> acceptFollowRequest({required String userId}) async {
    // POST /api/users/requests/:userId/accept
    await dio.post('/users/requests/$userId/accept');
  }

  @override
  Future<void> rejectFollowRequest({required String userId}) async {
    // POST /api/users/requests/:userId/reject
    await dio.post('/users/requests/$userId/reject');
  }

  // --- Bookmark ---

  @override
  Future<List<PostModel>> getBookmarks({required int page, required int limit}) async {
    // GET /api/users/bookmarks
    final response = await dio.get(
      '/users/bookmarks',
      queryParameters: {'page': page, 'limit': limit},
    );
    // Backend direkt post listesi dönüyor
    final List data = response.data['data'] ?? [];
    return data.map((e) => PostModel.fromJson(e)).toList();
  }

  @override
  Future<void> toggleBookmark({required String postId}) async {
    // POST /api/users/bookmarks/:postId
    await dio.post('/users/bookmarks/$postId');
  }

  // --- Engelleme / Şikayet ---

  @override
  Future<void> blockUser({required String userId}) async {
    // POST /api/users/:userId/block
    await dio.post('/users/$userId/block');
  }

  @override
  Future<void> reportUser({required String userId, required String reason, required String description}) async {
    // POST /api/users/:userId/report
    await dio.post(
      '/users/$userId/report',
      data: {
        'reason': reason,
        'description': description,
      },
    );
  }

  // --- Premium ---

  @override
  Future<bool> checkPremiumStatus() async {
    final response = await dio.get(ApiConstants.authMe);
    final user = UserModel.fromJson(response.data['data']);
    return user.isPremium;
  }
}