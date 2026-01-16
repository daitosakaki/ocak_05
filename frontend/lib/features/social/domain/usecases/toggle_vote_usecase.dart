import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class ToggleVoteUseCase implements UseCase<PostInteractionUpdate, Map<String, dynamic>> {
  final PostRepository repository;

  ToggleVoteUseCase(this.repository);

  @override
  Future<PostInteractionUpdate> call(Map<String, dynamic> params) async { // DÜZELTİLDİ: {} kaldırıldı
    return await repository.toggleVote(
      params['postId'] as String,
      params['type'] as String,
    );
  }
}