// Amaç: Bir kullanıcıyı takip eder veya takipten çıkarır. (Tek bir usecase içinde "duruma göre işlem yap" mantığı daha pratiktir).

import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/user_repository.dart';

class ToggleFollowUserUseCase implements UseCase<void, ToggleFollowUserParams> {
  final UserRepository repository;

  ToggleFollowUserUseCase(this.repository);

  @override
  Future<void> call(ToggleFollowUserParams params) async {
    return await repository.toggleFollow(userId: params.userId);
  }
}

class ToggleFollowUserParams extends Equatable {
  final String userId;

  const ToggleFollowUserParams({required this.userId});

  @override
  List<Object> get props => [userId];
}