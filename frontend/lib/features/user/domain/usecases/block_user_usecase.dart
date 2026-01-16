import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class BlockUserUseCase implements UseCase<void, String> {
  final UserRepository repository;

  BlockUserUseCase(this.repository);

  @override
  Future<void> call(String userId) async {
    return await repository.blockUser(userId: userId);
  }
}