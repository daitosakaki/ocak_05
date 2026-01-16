import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/utils/date_formatter.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/shared/widgets/secure_image.dart';

class QuotedPostCard extends StatelessWidget {
  final PostEntity originalPost;

  const QuotedPostCard({super.key, required this.originalPost});

  @override
  Widget build(BuildContext context) {
    // Medya var mı kontrolü (Sadece ilk görseli gösteririz)
    final hasMedia = originalPost.attachments.isNotEmpty;
    final firstMedia = hasMedia ? originalPost.attachments.first : null;

    return Container(
      margin: const EdgeInsets.only(top: 12.0),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.subtitleGrey.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. MİNİ HEADER
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  UserAvatar(user: originalPost.author, radius: 10), // Daha küçük avatar
                  const SizedBox(width: 8),
                  Text(
                    originalPost.author.fullName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "@${originalPost.author.username} • ${DateFormatter.toTimeAgo(originalPost.createdAt.toIso8601String())}",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.subtitleGrey),
                  ),
                ],
              ),
            ),

            // 2. METİN (Varsa)
            if (originalPost.text != null && originalPost.text!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0).copyWith(bottom: hasMedia ? 8 : 8),
                child: Text(
                  originalPost.text!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),

            // 3. MEDYA (Varsa - Tek Satır/Görsel)
            if (firstMedia != null && firstMedia.url != null)
              SizedBox(
                height: 200,
                width: double.infinity,
                child: SecureImage(
                  imageUrl: firstMedia.url!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
          ],
        ),
      ),
    );
  }
}