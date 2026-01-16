import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

class LoginWithAppleUseCase implements UseCase<UserEntity, void> {
  final AuthRepository repository;

  LoginWithAppleUseCase(this.repository);

  @override
  Future<UserEntity> call(void params) async {
    return await repository.loginWithApple();
  }
}
