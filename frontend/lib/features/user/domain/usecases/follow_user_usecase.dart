import 'package:equatable/equatable.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class FollowUserUseCase implements UseCase<void, FollowUserParams> {
  final UserRepository repository;

  FollowUserUseCase(this.repository);

  @override
  Future<void> call(FollowUserParams params) async {
    return await repository.toggleFollow(userId: params.userId);
  }
}

class FollowUserParams extends Equatable {
  final String userId;

  const FollowUserParams({required this.userId});

  @override
  List<Object> get props => [userId];
}