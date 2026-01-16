// lib/features/social/presentation/pages/create_post/widgets/create_post_app_bar.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class CreatePostAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isLoading;
  final bool canPost;
  final VoidCallback onSend;

  const CreatePostAppBar({
    super.key,
    required this.isLoading,
    required this.canPost,
    required this.onSend,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      leading: IconButton(
        icon: const Icon(AppIcons.close),
        onPressed: () => context.pop(),
      ),
      title: Text(
        t.strings.post.new_post,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      actions: [
        if (isLoading)
          const Padding(
            padding: EdgeInsets.all(4),
            child: AppIndicator(),
          )
        else
          IconButton(
            icon: Icon(
              AppIcons.send,
              color: canPost ? AppColors.primary : AppColors.subtitleGrey,
            ),
            onPressed: canPost ? onSend : null,
          ),
      ],
    );
  }
}