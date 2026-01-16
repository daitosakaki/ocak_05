import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class DeletePostUseCase implements UseCase<void, String> {
  final PostRepository repository;

  DeletePostUseCase(this.repository);

  @override
  Future<void> call(String postId) async {
    return await repository.deletePost(postId);
  }
}