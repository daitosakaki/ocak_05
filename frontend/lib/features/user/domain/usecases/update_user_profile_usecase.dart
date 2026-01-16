import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class UpdateUserProfileUseCase implements UseCase<UserEntity, UpdateProfileParams> {
  final UserRepository repository;

  UpdateUserProfileUseCase(this.repository);

  @override
  Future<UserEntity> call(UpdateProfileParams params) async {
    return await repository.updateProfile(
      firstName: params.firstName,
      lastName: params.lastName,
      bio: params.bio,
      website: params.website,
      username: params.username,
    );
  }
}

class UpdateProfileParams {
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? website;
  final String? username;

  UpdateProfileParams({
    this.firstName,
    this.lastName,
    this.bio,
    this.website,
    this.username,
  });
}