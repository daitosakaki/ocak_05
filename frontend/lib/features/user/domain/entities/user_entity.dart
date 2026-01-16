import 'package:equatable/equatable.dart';

enum UserAccessLevel { full, limited, blocked }

class UserEntity extends Equatable {
  final String? accessToken;
  final String? refreshToken;

  final String id;
  final String firebaseUid;
  final String email;
  final String username;

  final bool isMe;
  final bool isFollowing;
  final bool isRequested; // Takip isteği gönderildi mi?
  final bool isBlocked; // O beni engelledi mi?
  final bool isBlocking; // Ben onu engelledim mi?
  final UserAccessLevel accessLevel;

  final String publicKey;

  // Profil
  final String firstName;
  final String? lastName;
  final String? bio;
  final String? website;
  final String? profileImage;
  final String? headerImage;

  // Durumlar
  final bool isVerified;
  final bool isPremium;
  final bool isActive;
  final bool isOnboarded;
  final DateTime? lastActiveAt;

  // İstatistikler & Abonelik
  final UserStatsEntity stats;
  final UserSubscriptionEntity? subscription; // Null olabilir (Free user)
  final List<SubscriptionLogEntity> subscriptionHistory;
  final UserSettingsEntity? settings;

  // Helper Getter: Tam Ad
  String get fullName => lastName != null ? '$firstName $lastName' : firstName;

  const UserEntity({
    this.accessToken,
    this.refreshToken,
    required this.id,
    required this.firebaseUid,
    required this.email,
    required this.username,
    required this.firstName,
    this.lastName,
    this.bio,
    this.website,
    this.profileImage,
    this.headerImage,
    required this.isVerified,
    required this.isPremium,
    required this.isActive,
    required this.isOnboarded,
    required this.stats,
    this.subscription,
    this.subscriptionHistory = const [],
    this.lastActiveAt,
    this.settings,
    required this.publicKey,
    this.isMe = false,
    this.isFollowing = false,
    this.isRequested = false,
    this.isBlocked = false,
    this.isBlocking = false,
    this.accessLevel = UserAccessLevel.full,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, id, firebaseUid, email, username, firstName, lastName, isVerified, isPremium, stats, subscription, settings, isFollowing, isRequested, accessLevel];

  List<UserEntity>? operator [](int other) {
    return null;
  }
}

// =============================================================================
// YARDIMCI ENTITY'LER (User Stats & Subscription)
// =============================================================================

class UserStatsEntity extends Equatable {
  final int postsCount;
  final int followersCount;
  final int followingCount;

  const UserStatsEntity({required this.postsCount, required this.followersCount, required this.followingCount});

  @override
  List<Object> get props => [postsCount, followersCount, followingCount];
}

class UserSubscriptionEntity extends Equatable {
  final String? revenueCatId;
  final String? planId;
  final String status; // 'active', 'expired'
  final String? provider;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final DateTime? lastRenewalDate;
  final bool autoRenew;

  const UserSubscriptionEntity({
    this.revenueCatId,
    this.planId,
    required this.status,
    this.provider,
    this.startDate,
    this.expiryDate,
    this.lastRenewalDate,
    required this.autoRenew,
  });

  @override
  List<Object?> get props => [planId, status, expiryDate, autoRenew];
}

class SubscriptionLogEntity extends Equatable {
  final String? periodId;
  final String? planId;
  final String? provider;
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? price;

  const SubscriptionLogEntity({this.periodId, this.planId, this.provider, this.status, this.startDate, this.endDate, this.price});

  @override
  List<Object?> get props => [periodId, status, startDate];
}

class UserSettingsEntity extends Equatable {
  final bool isPrivateAccount;
  final String language;
  final String theme;

  const UserSettingsEntity({required this.isPrivateAccount, required this.language, required this.theme});

  @override
  List<Object?> get props => [isPrivateAccount, language, theme];
}
