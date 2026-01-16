import '../../../../core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class GetMyProfileUseCase implements UseCase<UserEntity, NoParams> {
  final UserRepository repository;

  GetMyProfileUseCase(this.repository);

  @override
  Future<UserEntity> call(NoParams params) async {
    return await repository.getMyProfile();
  }
}