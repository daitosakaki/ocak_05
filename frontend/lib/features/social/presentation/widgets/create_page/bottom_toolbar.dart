// lib/features/social/presentation/pages/create_post/widgets/bottom_toolbar.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';

class BottomToolbar extends StatelessWidget {
  final CreatePostState state;

  const BottomToolbar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CreatePostCubit>();

    return Container(
      width: double.infinity,
      height: 72,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.subtitleGrey),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: cubit.pickImages,
            icon: const Icon(AppIcons.image, size: 28),
            tooltip: t.strings.post.gallery,
          ),
          IconButton(
            onPressed: cubit.pickCameraImage,
            icon: const Icon(AppIcons.camera, size: 28),
            tooltip: t.strings.post.camera,
          ),
          IconButton(
            onPressed: cubit.pickVideo,
            icon: const Icon(AppIcons.video, size: 30),
            tooltip: t.strings.post.video,
          ),
          const Spacer(),
          IconButton(
            onPressed: cubit.togglePoll,
            icon: Icon(
              AppIcons.poll,
              color: state.isPollActive
                  ? AppColors.primary
                  : AppColors.subtitleGrey,
              size: 28,
            ),
            tooltip: t.strings.post.poll.poll,
          ),
        ],
      ),
    );
  }
}