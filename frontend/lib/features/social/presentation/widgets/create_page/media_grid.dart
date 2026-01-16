// lib/features/social/presentation/pages/create_post/widgets/media_grid.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';

class MediaGrid extends StatelessWidget {
  final List<File> files;
  final MediaType mediaType;

  const MediaGrid({
    super.key,
    required this.files,
    required this.mediaType,
  });

  @override
  Widget build(BuildContext context) {
    if (mediaType == MediaType.video && files.isNotEmpty) {
      return SliverToBoxAdapter(
        child: VideoPreview(
          onDelete: () => context.read<CreatePostCubit>().removeFile(0),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      delegate: SliverChildBuilderDelegate(
            (context, index) => ImageGridItem(
          file: files[index],
          onDelete: () => context.read<CreatePostCubit>().removeFile(index),
        ),
        childCount: files.length,
      ),
    );
  }
}

class VideoPreview extends StatelessWidget {
  final VoidCallback onDelete;

  const VideoPreview({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(
              AppIcons.play,
              size: 50,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: DeleteButton(onPressed: onDelete),
        ),
      ],
    );
  }
}

class ImageGridItem extends StatelessWidget {
  final File file;
  final VoidCallback onDelete;

  const ImageGridItem({
    super.key,
    required this.file,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(file, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: DeleteButton(onPressed: onDelete),
        ),
      ],
    );
  }
}

class DeleteButton extends StatelessWidget {
  final VoidCallback onPressed;

  const DeleteButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          AppIcons.close,
          size: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}