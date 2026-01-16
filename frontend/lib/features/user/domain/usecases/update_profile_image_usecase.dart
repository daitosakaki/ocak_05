import 'dart:io';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class UpdateProfileImageUseCase implements UseCase<UserEntity, UpdateProfileImageParams> {
  final UserRepository repository;

  UpdateProfileImageUseCase(this.repository);

  @override
  Future<UserEntity> call(UpdateProfileImageParams params) async {
    return await repository.updateProfileImage(
      imageFile: params.imageFile,
      isHeader: params.isHeader,
    );
  }
}

class UpdateProfileImageParams {
  final File imageFile;
  final bool isHeader;

  UpdateProfileImageParams({required this.imageFile, required this.isHeader});
}