import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class ToggleBookmarkUseCase implements UseCase<void, String> {
  final UserRepository repository;

  ToggleBookmarkUseCase(this.repository);

  @override
  Future<void> call(String postId) async {
    return await repository.toggleBookmark(postId);
  }
}