import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/core/services/media_service.dart';
import 'package:super_app/features/user/domain/usecases/update_profile_image_usecase.dart';
import 'package:super_app/features/user/domain/usecases/update_user_profile_usecase.dart';
import 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final UpdateUserProfileUseCase _updateUserProfileUseCase;
  final UpdateProfileImageUseCase _updateProfileImageUseCase;
  final MediaService _mediaService;

  EditProfileCubit({
    required UpdateUserProfileUseCase updateUserProfileUseCase,
    required UpdateProfileImageUseCase updateProfileImageUseCase,
    required MediaService mediaService,
  })  : _updateUserProfileUseCase = updateUserProfileUseCase,
        _updateProfileImageUseCase = updateProfileImageUseCase,
        _mediaService = mediaService,
        super(const EditProfileState());

  Future<void> pickImage({
    required bool isHeader,
    required ImageSource source,
  }) async {
    try {
      // Servis kullanımı
      final File? file = await _mediaService.pickImage(source: source);

      if (file != null) {
        await updateProfileImage(file, isHeader: isHeader);
      }
    } catch (e) {
      emit(state.copyWith(
        status: EditProfileStatus.failure,
        errorMessage: e.toString(), // Exception mesajını yakala
      ));
    }
  }

  /// Metin tabanlı bilgileri günceller
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? website,
    String? username,
  }) async {
    emit(state.copyWith(status: EditProfileStatus.loading));

    try {
      final updatedUser = await _updateUserProfileUseCase.call(
        UpdateProfileParams(
          firstName: firstName,
          lastName: lastName,
          bio: bio,
          website: website,
          username: username,
        ),
      );
      emit(state.copyWith(status: EditProfileStatus.success, user: updatedUser));
    } on ServerException catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failure, errorMessage: "Profil güncellenemedi."));
    }
  }

  /// Profil veya kapak fotoğrafını günceller
  Future<void> updateProfileImage(File imageFile, {bool isHeader = false}) async {
    emit(state.copyWith(status: EditProfileStatus.loading));

    try {
      final updatedUser = await _updateProfileImageUseCase.call(
        UpdateProfileImageParams(imageFile: imageFile, isHeader: isHeader),
      );
      emit(state.copyWith(status: EditProfileStatus.success, user: updatedUser));
    } on ServerException catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failure, errorMessage: "Resim yüklenemedi."));
    }
  }
}