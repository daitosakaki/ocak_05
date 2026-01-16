import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class ReplyToPostUseCase {
  final PostRepository repository;

  ReplyToPostUseCase(this.repository);

  Future<PostEntity> call({required String postId, required String content}) async {
    return await repository.replyToPost(postId, content);
  }
}