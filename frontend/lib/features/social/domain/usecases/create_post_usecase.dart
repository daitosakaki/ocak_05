import 'dart:io';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class CreatePostUseCase implements UseCase<PostEntity, CreatePostParams> {
  final PostRepository repository;

  CreatePostUseCase(this.repository);

  @override
  Future<PostEntity> call(CreatePostParams params) async {
    return await repository.createPost(
      content: params.content,
      files: params.files,
      isVideo: params.isVideo,
      pollQuestion: params.pollQuestion,
      pollOptions: params.pollOptions,
      pollDuration: params.pollDuration,
    );
  }
}

class CreatePostParams {
  final String content;
  final List<File>? files;
  final bool isVideo;
  final String? pollQuestion;
  final List<String>? pollOptions;
  final int? pollDuration;

  CreatePostParams({required this.content, this.files, this.isVideo = false, this.pollQuestion, this.pollOptions, this.pollDuration});

  List<Object?> get props => [content, files, isVideo, pollQuestion, pollOptions, pollDuration];
}
