import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/user_repository.dart';

class DeleteAccountUseCase implements UseCase<void, DeleteAccountParams> {
  final UserRepository repository;

  DeleteAccountUseCase(this.repository);

  @override
  Future<void> call(DeleteAccountParams params) async {
    return await repository.deleteAccount(password: params.password);
  }
}

class DeleteAccountParams extends Equatable {
  final String password; // Güvenlik için şifre onayı istenir

  const DeleteAccountParams({required this.password});

  @override
  List<Object> get props => [password];
}