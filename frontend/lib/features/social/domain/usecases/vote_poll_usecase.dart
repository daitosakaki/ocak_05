import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class VotePollUseCase {
  final PostRepository repository;

  VotePollUseCase(this.repository);

  Future<PostInteractionUpdate> call({
    required String postId,
    required String optionId,
  }) async {
    return await repository.votePoll(postId, optionId);
  }
}