import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<void, void> {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  @override
  Future<void> call(void params) async {
    return await repository.logout();
  }
}