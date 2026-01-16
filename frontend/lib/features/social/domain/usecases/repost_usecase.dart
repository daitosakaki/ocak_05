import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class RepostUseCase implements UseCase<PostInteractionUpdate, Map<String, dynamic>> {
  final PostRepository repository;

  RepostUseCase(this.repository);

  @override
  Future<PostInteractionUpdate> call(Map<String, dynamic> params) async {
    return await repository.repostPost(
      params['postId'] as String,
      params['quoteText'] as String?,
    );
  }
}