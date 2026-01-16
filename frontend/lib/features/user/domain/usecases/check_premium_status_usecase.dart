import '../../../../core/usecase/usecase.dart';
import '../repositories/user_repository.dart';

class CheckPremiumStatusUseCase implements UseCase<bool, NoParams> {
  final UserRepository repository;

  CheckPremiumStatusUseCase(this.repository);

  @override
  Future<bool> call(NoParams params) async {
    return await repository.checkPremiumStatus();
  }
}