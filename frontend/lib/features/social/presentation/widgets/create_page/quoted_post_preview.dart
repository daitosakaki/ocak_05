// lib/features/social/presentation/pages/create_post/widgets/quoted_post_preview.dart

import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

class QuotedPostPreview extends StatelessWidget {
  final PostEntity post;
  final VoidCallback onRemove;

  const QuotedPostPreview({super.key, required this.post, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.subtitleGrey.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AuthorInfo(author: post.author),
              const SizedBox(height: 8),
              _PostContent(text: post.text),
            ],
          ),
        ),
        _RemoveButton(onTap: onRemove),
      ],
    );
  }
}

class _AuthorInfo extends StatelessWidget {
  final dynamic author; // Replace with actual Author type

  const _AuthorInfo({required this.author});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 10,
          backgroundImage: author.profileImage != null ? NetworkImage(author.profileImage!) : null,
          child: author.profileImage == null ? const Icon(AppIcons.user, size: 12) : null,
        ),
        const SizedBox(width: 8),
        Text(author.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 4),
        Text("@${author.username}", style: TextStyle(color: AppColors.subtitleGrey, fontSize: 12)),
      ],
    );
  }
}

class _PostContent extends StatelessWidget {
  final String? text;

  const _PostContent({required this.text});

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) return const SizedBox.shrink();

    return Text(text!, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14));
  }
}

class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 4,
      right: 4,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), shape: BoxShape.circle),
          child: const Icon(AppIcons.close, size: 14),
        ),
      ),
    );
  }
}
