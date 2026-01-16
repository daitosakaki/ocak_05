import 'dart:io';
import 'package:super_app/features/social/data/models/post_model.dart';
import 'package:super_app/features/user/data/models/user_model.dart';

abstract class UserRemoteDataSource {
  // Temel Profil İşlemleri
  Future<UserModel> getMyProfile();
  Future<UserModel> getUserProfile({required String userId});
  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? website,
    String? username,
  });
  Future<UserModel> updateProfileImage({required File imageFile, required bool isHeader});
  Future<void> deleteAccount({required String password});

  // Arama
  Future<List<UserModel>> searchUsers({required String query});

  // Takip İşlemleri
  Future<String> toggleFollow({required String userId}); // Durum stringi döner: 'following', 'requested', 'none'
  Future<List<UserModel>> getFollowers({required String userId, required int page, required int limit});
  Future<List<UserModel>> getFollowings({required String userId, required int page, required int limit});

  // Takip İstekleri
  Future<List<dynamic>> getFollowRequests(); // {requestId, user, createdAt} döner
  Future<void> acceptFollowRequest({required String userId}); // userId burada isteği atanın ID'si
  Future<void> rejectFollowRequest({required String userId});

  // Bookmark İşlemleri
  // Backend artık doğrudan Post listesi dönüyor
  Future<List<PostModel>> getBookmarks({required int page, required int limit});
  Future<void> toggleBookmark({required String postId});

  // Engelleme ve Şikayet
  Future<void> blockUser({required String userId});
  Future<void> reportUser({required String userId, required String reason, required String description});

  // Premium
  Future<bool> checkPremiumStatus();
}