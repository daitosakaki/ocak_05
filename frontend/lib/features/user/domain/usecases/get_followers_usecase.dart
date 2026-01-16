import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class GetFollowersUseCase implements UseCase<List<UserEntity>, UserListParams> {
  final UserRepository repository;

  GetFollowersUseCase(this.repository);

  @override
  Future<List<UserEntity>> call(UserListParams params) async {
    return await repository.getFollowers(
      userId: params.userId,
      page: params.page,
      limit: params.limit,
    );
  }
}

// Ortak Parametre Sınıfı (GetFollowingsUseCase için de kullanılabilir)
class UserListParams {
  final String userId;
  final int page;
  final int limit;

  UserListParams({required this.userId, required this.page, required this.limit});

  List<Object> get props => [userId, page, limit];
}