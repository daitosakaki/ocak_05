import 'dart:io';

import 'package:super_app/features/social/domain/entities/post_entity.dart'; // Post Entity import edilmeli
import 'package:super_app/features/user/domain/entities/user_entity.dart';

abstract class UserRepository {
  // --- Profil ---
  Future<UserEntity> getMyProfile();

  Future<UserEntity> getUserProfile({required String userId});

  Future<UserEntity> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? website,
    String? username,
  });

  Future<UserEntity> updateProfileImage({
    required File imageFile,
    required bool isHeader,
  });

  Future<void> deleteAccount({required String password});

  // --- Sosyal Etkileşim (Takip & Arama) ---

  /// Kullanıcı arama
  Future<List<UserEntity>> searchUsers({required String query});

  /// Takip et / Takipten çık (Toggle)
  Future<void> toggleFollow({required String userId});

  /// Takipçileri getir
  Future<List<UserEntity>> getFollowers({
    required String userId,
    required int page,
    required int limit,
  });

  /// Takip edilenleri getir
  Future<List<UserEntity>> getFollowings({
    required String userId,
    required int page,
    required int limit,
  });

  // --- Takip İstekleri (Gizli Hesaplar İçin) ---

  /// Gelen takip isteklerini listele
  /// (Dönüş tipi, UserEntity veya özel bir RequestEntity olabilir. Şimdilik dynamic/UserEntity listesi)
  Future<List<dynamic>> getFollowRequests();

  /// İsteği kabul et
  Future<void> acceptFollowRequest({required String userId});

  /// İsteği reddet
  Future<void> rejectFollowRequest({required String userId});

  // --- Bookmark (Kaydedilenler) ---

  /// Kaydedilen gönderileri listele (Backend Post objesi dönüyor)
  Future<List<PostEntity>> getMyBookmarks({
    required int page,
    required int limit,
  });

  /// Gönderiyi kaydet / kayıttan çıkar
  Future<void> toggleBookmark(String postId);

  // --- Güvenlik & Moderasyon ---

  Future<void> blockUser({required String userId});

  Future<void> reportUser({
    required String userId,
    required String reason,
    required String description,
  });

  // --- Premium ---
  Future<bool> checkPremiumStatus();
}