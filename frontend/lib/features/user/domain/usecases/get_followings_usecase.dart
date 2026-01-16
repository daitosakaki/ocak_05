import 'package:super_app/features/user/domain/usecases/get_followers_usecase.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class GetFollowingsUseCase implements UseCase<List<UserEntity>, UserListParams> {
  final UserRepository repository;

  GetFollowingsUseCase(this.repository);

  @override
  Future<List<UserEntity>> call(UserListParams params) async {
    return await repository.getFollowings(
      userId: params.userId,
      page: params.page,
      limit: params.limit,
    );
  }
}