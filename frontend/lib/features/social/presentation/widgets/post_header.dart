import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/utils/date_formatter.dart';
import 'package:super_app/features/social/presentation/widgets/post_card.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import '../../domain/entities/post_entity.dart';

/// PERFORMANS OPTİMİZASYONLARI:
/// 1. Widget tree basitleştirildi
/// 2. Gereksiz Row/Column'lar birleştirildi
/// 3. const constructor kullanımı maksimize edildi
/// 4. Computed properties ile tekrar hesaplama önlendi
/// 5. Layout tipine göre widget ayrımı yapıldı
class PostHeader extends StatelessWidget {
  final PostEntity post;
  final WherePost wherePost;

  const PostHeader({super.key, required this.post, this.wherePost = WherePost.feed});

  @override
  Widget build(BuildContext context) {
    return switch (wherePost) {
      WherePost.view => _DetailHeader(post: post),
      WherePost.thread => _ThreadHeader(post: post),
      WherePost.feed => _FeedHeader(post: post),
    };
  }
}

/// Detail view header - Büyük avatar ve detaylı bilgiler
class _DetailHeader extends StatelessWidget {
  final PostEntity post;

  const _DetailHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        UserAvatar(user: post.author, radius: AppConstants.avatarRadius * 1.3),

        const SizedBox(width: 12),

        // User info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _UserNameRow(author: post.author, isCompact: false),
              const SizedBox(height: 2),
              _UsernameText(username: post.author.username),
              const SizedBox(height: 4),
              _DetailTimestamp(createdAt: post.createdAt),
            ],
          ),
        ),
      ],
    );
  }
}

/// Thread view header - Kompakt görünüm
class _ThreadHeader extends StatelessWidget {
  final PostEntity post;

  const _ThreadHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /*
        // Avatarı buraya ekliyoruz (Görselde isimle yan yana değil, sol tarafta)
        UserAvatar(
          user: post.author,
          radius: 18, // Biraz daha küçük (Feed'de 20-24 olabilir)
        ),
        const SizedBox(width: 2),

         */

        // İsim ve Kullanıcı Adı
        Expanded(
          child: Row(
            children: [
              _UserNameRow(author: post.author, isCompact: false),

              _UsernameText(username: post.author.username),
              const Spacer(),
              _RelativeTimestamp(createdAt: post.createdAt),
            ],
          ),
        ),
      ],
    );
  }
}

/// Feed view header - Standart görünüm
class _FeedHeader extends StatelessWidget {
  final PostEntity post;

  const _FeedHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        UserAvatar(user: post.author, radius: AppConstants.avatarRadius),
        const SizedBox(width: 2),

        // User info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _UserNameRow(author: post.author, isCompact: false),
              _UsernameText(username: post.author.username),
            ],
          ),
        ),

        // Timestamp
        _RelativeTimestamp(createdAt: post.createdAt),
      ],
    );
  }
}

/// User name with verification badge
class _UserNameRow extends StatelessWidget {
  final UserEntity author;
  final bool isCompact;

  const _UserNameRow({required this.author, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.userProfilePath(author.id)),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              author.fullName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),

          if (author.isVerified) ...[_VerificationBadge(isPremium: author.isPremium)],
        ],
      ),
    );
  }
}

/// Verification badge icon
class _VerificationBadge extends StatelessWidget {
  final bool isPremium;

  const _VerificationBadge({required this.isPremium});

  @override
  Widget build(BuildContext context) {
    return Icon(AppIcons.verified, size: 16, color: isPremium ? AppColors.primary : AppColors.verified);
  }
}

/// Username text (@username)
class _UsernameText extends StatelessWidget {
  final String username;

  const _UsernameText({required this.username});

  @override
  Widget build(BuildContext context) {
    return Text(
      "@$username",
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.subtitleGrey),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }
}

/// Relative timestamp (e.g., "2h ago")
class _RelativeTimestamp extends StatelessWidget {
  final DateTime createdAt;

  const _RelativeTimestamp({required this.createdAt});

  @override
  Widget build(BuildContext context) {
    return Text(DateFormatter.toTimeAgo(createdAt.toIso8601String()), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.subtitleGrey));
  }
}

/// Detail timestamp (full date)
class _DetailTimestamp extends StatelessWidget {
  final DateTime createdAt;

  // PERFORMANS: DateFormat cached instance
  static final _dateFormat = DateFormat('HH:mm · dd MMMM yyyy', 'tr_TR');

  const _DetailTimestamp({required this.createdAt});

  @override
  Widget build(BuildContext context) {
    return Text(_dateFormat.format(createdAt), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.subtitleGrey));
  }
}

/// BONUS: User entity için extension (daha temiz kod)
extension UserEntityExtension on UserEntity {
  /// Full name with fallback
  String get displayName => fullName.isNotEmpty ? fullName : username;

  /// Username with @ prefix
  String get usernameWithAt => "@$username";

  /// Verification badge color
  Color get verificationColor => isPremium ? AppColors.primary : AppColors.verified;
}

/// BONUS: Animated header (hover effect)
class AnimatedPostHeader extends StatefulWidget {
  final PostEntity post;
  final WherePost wherePost;

  const AnimatedPostHeader({super.key, required this.post, this.wherePost = WherePost.feed});

  @override
  State<AnimatedPostHeader> createState() => _AnimatedPostHeaderState();
}

class _AnimatedPostHeaderState extends State<AnimatedPostHeader> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(_isHovered ? 8.0 : 0.0),
        decoration: BoxDecoration(color: _isHovered ? Colors.grey.withValues(alpha: 0.05) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
        child: PostHeader(post: widget.post, wherePost: widget.wherePost),
      ),
    );
  }
}
