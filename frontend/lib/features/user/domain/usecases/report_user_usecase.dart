import 'package:equatable/equatable.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class ReportUserUseCase implements UseCase<void, ReportUserParams> {
  final UserRepository repository;

  ReportUserUseCase(this.repository);

  @override
  Future<void> call(ReportUserParams params) async {
    return await repository.reportUser(
      userId: params.userId,
      reason: params.reason,
      description: params.description,
    );
  }
}

class ReportUserParams extends Equatable {
  final String userId;
  final String reason;
  final String description;

  const ReportUserParams({
    required this.userId,
    required this.reason,
    required this.description,
  });

  @override
  List<Object> get props => [userId, reason, description];
}