import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/features/social/domain/entities/attachment_entity.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_cubit.dart';
import 'package:super_app/features/social/presentation/widgets/post_media_carousel.dart';
import 'package:super_app/features/social/presentation/widgets/post_poll_display.dart';

class PostBody extends StatelessWidget {
  final PostEntity post;

  const PostBody({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Post Metni
        if (post.text != null && post.text!.isNotEmpty) Text(post.text!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4)),

        // --- BODY (Metin ve Medya) ---
        if (post.text != null || (post.attachments.isNotEmpty && !post.attachments.any((a) => a.type == AttachmentType.poll)))
          PostMediaCarousel(mediaUrls: post.attachments.map((a) => a.url ?? '').toList()),

        // --- ANKET (Varsa) ---
        if (post.attachments.any((a) => a.type == AttachmentType.poll))
          Padding(
            padding: const EdgeInsets.only(left: AppConstants.avatarRadius, top: 12.0),
            child: PostPollDisplay(
              poll: post.attachments.firstWhere((a) => a.type == AttachmentType.poll),
              onVote: (optionId) {
                context.read<PostItemCubit>().votePoll(optionId);
              },
            ),
          ),
      ],
    );
  }
}
