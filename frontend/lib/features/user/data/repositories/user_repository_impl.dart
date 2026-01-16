import 'dart:io';

import 'package:super_app/features/social/domain/entities/post_entity.dart'; // Post Entity import edilmeli
import 'package:super_app/features/user/data/datasources/user_remote_datasource.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserEntity> getMyProfile() async {
    return await remoteDataSource.getMyProfile();
  }

  @override
  Future<UserEntity> getUserProfile({required String userId}) async {
    return await remoteDataSource.getUserProfile(userId: userId);
  }

  @override
  Future<UserEntity> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? website,
    String? username,
  }) async {
    return await remoteDataSource.updateProfile(
      firstName: firstName,
      lastName: lastName,
      bio: bio,
      website: website,
      username: username,
    );
  }

  @override
  Future<UserEntity> updateProfileImage({required File imageFile, required bool isHeader}) async {
    return await remoteDataSource.updateProfileImage(imageFile: imageFile, isHeader: isHeader);
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    await remoteDataSource.deleteAccount(password: password);
  }

  // --- Takip ve Arama ---

  @override
  Future<List<UserEntity>> searchUsers({required String query}) async {
    return await remoteDataSource.searchUsers(query: query);
  }

  @override
  Future<void> toggleFollow({required String userId}) async {
    await remoteDataSource.toggleFollow(userId: userId);
  }

  @override
  Future<List<UserEntity>> getFollowers({required String userId, required int page, required int limit}) async {
    return await remoteDataSource.getFollowers(userId: userId, page: page, limit: limit);
  }

  @override
  Future<List<UserEntity>> getFollowings({required String userId, required int page, required int limit}) async {
    return await remoteDataSource.getFollowings(userId: userId, page: page, limit: limit);
  }

  @override
  Future<List<dynamic>> getFollowRequests() async {
    // Domain katmanında FollowRequestEntity oluşturulabilir, şimdilik dynamic
    return await remoteDataSource.getFollowRequests();
  }

  @override
  Future<void> acceptFollowRequest({required String userId}) async {
    await remoteDataSource.acceptFollowRequest(userId: userId);
  }

  @override
  Future<void> rejectFollowRequest({required String userId}) async {
    await remoteDataSource.rejectFollowRequest(userId: userId);
  }

  // --- Bookmark ---

  // NOT: Domain'deki interface dönüş tipini List<PostEntity> olarak güncellemelisiniz.
  @override
  Future<List<PostEntity>> getMyBookmarks({required int page, required int limit}) async {
    return await remoteDataSource.getBookmarks(page: page, limit: limit);
  }

  @override
  Future<void> toggleBookmark(String postId) async {
    await remoteDataSource.toggleBookmark(postId: postId);
  }

  // --- Diğer ---

  @override
  Future<void> blockUser({required String userId}) async {
    await remoteDataSource.blockUser(userId: userId);
  }

  @override
  Future<void> reportUser({required String userId, required String reason, required String description}) async {
    await remoteDataSource.reportUser(userId: userId, reason: reason, description: description);
  }

  @override
  Future<bool> checkPremiumStatus() async {
    return await remoteDataSource.checkPremiumStatus();
  }
}