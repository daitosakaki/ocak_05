import '../../domain/entities/user_entity.dart';
import 'user_stats_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    super.accessToken,
    super.refreshToken,
    required super.id,
    required super.firebaseUid,
    required super.email,
    required super.username,
    required super.firstName,

    super.lastName,
    super.bio,
    super.website,
    super.profileImage,
    super.headerImage,
    required super.isVerified,
    required super.isPremium,
    required super.isActive,
    required super.isOnboarded,
    required super.publicKey,
    required super.stats, // UserStatsEntity tipinde
    super.subscription, // UserSubscriptionEntity tipinde
    required super.subscriptionHistory, // List<SubscriptionLogEntity>
    super.lastActiveAt,super.isMe,
    super.isFollowing,
    super.isRequested,
    super.isBlocked,
    super.isBlocking,
    super.accessLevel,
  });

  /// MongoDB'den gelen JSON verisini modele çevirir.
  factory UserModel.fromJson(Map<String, dynamic> json) {

    UserAccessLevel parseAccessLevel(String? level) {
      switch (level) {
        case 'limited': return UserAccessLevel.limited;
        case 'blocked': return UserAccessLevel.blocked;
        case 'full':
        default: return UserAccessLevel.full;
      }
    }

    return UserModel(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      id: json['_id'] as String,
      firebaseUid: json['firebaseUid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? 'Unknown',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String?,
      bio: json['bio'] as String?,
      website: json['website'] as String?,
      profileImage: json['profileImage'] as String?,
      headerImage: json['headerImage'] as String?,
      publicKey: json['publicKey'] ?? '',
      // Boolean değerler (Default false)
      isVerified: json['isVerified'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      isOnboarded: json['isOnboarded'] as bool? ?? false,
      isMe: json['isMe'] ?? false,
      isFollowing: json['isFollowing'] ?? false,
      isRequested: json['isRequested'] ?? false,
      isBlocked: json['isBlocked'] ?? false,
      isBlocking: json['isBlocking'] ?? false,
      accessLevel: parseAccessLevel(json['accessLevel']),
      // Nested Object: Stats
      stats: UserStatsModel.fromJson(json['stats'] ?? {}),

      // Nested Object: Subscription
      subscription: json['subscription'] != null
          ? UserSubscriptionModel.fromJson(json['subscription'])
          : null,

      // Array: Subscription History
      subscriptionHistory:
          (json['subscriptionHistory'] as List<dynamic>?)
              ?.map((e) => SubscriptionLogModel.fromJson(e))
              .toList() ??
          [],

      lastActiveAt: DateTime.tryParse(json['lastActiveAt'] ?? ''),
    );
  }

  /// Sadece ID bilinen, diğer verileri henüz çekilmemiş kullanıcılar için placeholder
  /// (Post modelinde author populate edilmediğinde kullanılır)
  factory UserModel.fromId(String id) {
    return UserModel(
      id: id,
      firebaseUid: '',
      email: '',
      username: '',
      firstName: '',
      isVerified: false,
      isPremium: false,
      isActive: true,
      isOnboarded: false,
      stats: const UserStatsModel(
        postsCount: 0,
        followersCount: 0,
        followingCount: 0,
      ),
      subscriptionHistory: const [], publicKey: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firebaseUid': firebaseUid,
      'email': email,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'bio': bio,
      'website': website,
      'profileImage': profileImage,
      'headerImage': headerImage,
      'isVerified': isVerified,
      'isPremium': isPremium,
      'isActive': isActive,
      'isOnboarded': isOnboarded,
      'publicKey': publicKey,
      'stats': (stats as UserStatsModel).toJson(),
      'subscription': subscription != null
          ? (subscription as UserSubscriptionModel).toJson()
          : null,
      'subscriptionHistory': subscriptionHistory
          .map((e) => (e as SubscriptionLogModel).toJson())
          .toList(),
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }
}

// =============================================================================
// YARDIMCI MODELLER: Abonelik Sistemi
// =============================================================================

class UserSubscriptionModel extends UserSubscriptionEntity {
  const UserSubscriptionModel({
    super.revenueCatId,
    super.planId,
    required super.status,
    super.provider,
    super.startDate,
    super.expiryDate,
    super.lastRenewalDate,
    required super.autoRenew,
  });

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return UserSubscriptionModel(
      revenueCatId: json['revenueCatId'] as String?,
      planId: json['planId'] as String?,
      status: json['status'] as String? ?? 'expired',
      provider: json['provider'] as String?,
      startDate: DateTime.tryParse(json['startDate'] ?? ''),
      expiryDate: DateTime.tryParse(json['expiryDate'] ?? ''),
      lastRenewalDate: DateTime.tryParse(json['lastRenewalDate'] ?? ''),
      autoRenew: json['autoRenew'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'revenueCatId': revenueCatId,
      'planId': planId,
      'status': status,
      'provider': provider,
      'startDate': startDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'lastRenewalDate': lastRenewalDate?.toIso8601String(),
      'autoRenew': autoRenew,
    };
  }
}

class SubscriptionLogModel extends SubscriptionLogEntity {
  const SubscriptionLogModel({
    super.periodId,
    super.planId,
    super.provider,
    super.status,
    super.startDate,
    super.endDate,
    super.price,
  });

  factory SubscriptionLogModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionLogModel(
      periodId: json['periodId'] as String?,
      planId: json['planId'] as String?,
      provider: json['provider'] as String?,
      status: json['status'] as String?,
      startDate: DateTime.tryParse(json['startDate'] ?? ''),
      endDate: DateTime.tryParse(json['endDate'] ?? ''),
      price: (json['price'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'periodId': periodId,
      'planId': planId,
      'provider': provider,
      'status': status,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'price': price,
    };
  }
}
