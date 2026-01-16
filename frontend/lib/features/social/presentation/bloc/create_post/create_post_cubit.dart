// lib/features/social/presentation/bloc/create_post/create_post_cubit.dart

import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/services/media_service.dart';
import 'package:super_app/core/utils/date_utils.dart';
import 'package:super_app/features/social/domain/usecases/create_post_usecase.dart';

part 'create_post_state.dart';

class CreatePostCubit extends Cubit<CreatePostState> {
  final CreatePostUseCase _createPostUseCase;
  final MediaService _mediaService;

  static const int _maxImageLimit = 10;

  CreatePostCubit({
    required CreatePostUseCase createPostUseCase,
    required MediaService mediaService,
  })  : _createPostUseCase = createPostUseCase,
        _mediaService = mediaService,
        super(const CreatePostState());

  // ✅ CONTENT GÜNCELLEME - UI'dan çağrılacak
  void updateContent(String content) {
    emit(state.copyWith(content: content));
  }

  /// 🖼️ Galeriden Çoklu Fotoğraf Seçimi
  Future<void> pickImages() async {
    if (state.mediaType == MediaType.video) return;

    if (state.selectedFiles.length >= _maxImageLimit) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: "En fazla $_maxImageLimit fotoğraf seçebilirsiniz.",
      ));
      await Future.delayed(const Duration(milliseconds: 100));
      emit(state.copyWith(status: CreatePostStatus.initial));
      return;
    }

    try {
      final List<File> files = await _mediaService.pickMultiImage();

      if (files.isNotEmpty) {
        int remaining = _maxImageLimit - state.selectedFiles.length;
        List<File> newFiles = files.take(remaining).toList();

        emit(state.copyWith(
          selectedFiles: [...state.selectedFiles, ...newFiles],
          mediaType: MediaType.image,
          status: CreatePostStatus.initial,
        ));

        if (files.length > remaining) {
          emit(state.copyWith(
            status: CreatePostStatus.failure,
            errorMessage: "Sınır aşıldığı için sadece ilk $remaining resim eklendi.",
          ));
        }
      }
    } catch (e) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: "Resimler seçilirken hata oluştu.",
      ));
    }
  }

  /// 📸 Kameradan Fotoğraf Çekme
  Future<void> pickCameraImage() async {
    if (state.mediaType == MediaType.video) return;

    if (state.selectedFiles.length >= _maxImageLimit) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: "En fazla $_maxImageLimit fotoğraf seçebilirsiniz.",
      ));
      return;
    }

    try {
      final File? file = await _mediaService.pickImage(
        source: ImageSource.camera,
      );

      if (file != null) {
        emit(state.copyWith(
          selectedFiles: [...state.selectedFiles, file],
          mediaType: MediaType.image,
          status: CreatePostStatus.initial,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: "Kamera açılırken hata oluştu.",
      ));
    }
  }

  /// 🎥 Video Seçimi
  Future<void> pickVideo() async {
    if (state.selectedFiles.isNotEmpty && state.mediaType == MediaType.image) {
      return;
    }

    try {
      final File? video = await _mediaService.pickVideo(
        source: ImageSource.gallery,
      );

      if (video != null) {
        emit(state.copyWith(
          selectedFiles: [video],
          mediaType: MediaType.video,
          status: CreatePostStatus.initial,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: "Video seçilemedi veya süre sınırı aşıldı.",
      ));
    }
  }

  /// 🗑️ Dosya Silme
  void removeFile(int index) {
    if (index >= state.selectedFiles.length) return;
    final newFiles = List<File>.from(state.selectedFiles)..removeAt(index);
    emit(state.copyWith(
      selectedFiles: newFiles,
      mediaType: newFiles.isEmpty ? MediaType.none : state.mediaType,
    ));
  }

  // ===========================================================================
  // 📊 ANKET İŞLEMLERİ
  // ===========================================================================

  void togglePoll() {
    emit(state.copyWith(isPollActive: !state.isPollActive));
  }

  void updatePollQuestion(String text) {
    emit(state.copyWith(pollQuestion: text));
  }

  void updatePollOption(int index, String text) {
    if (index >= state.pollOptions.length) return;
    final newOptions = List<String>.from(state.pollOptions);
    newOptions[index] = text;
    emit(state.copyWith(pollOptions: newOptions));
  }

  void addPollOption() {
    if (state.pollOptions.length < 4) {
      emit(state.copyWith(pollOptions: [...state.pollOptions, '']));
    }
  }

  void removePollOption(int index) {
    if (state.pollOptions.length > 2) {
      final newOptions = List<String>.from(state.pollOptions)..removeAt(index);
      emit(state.copyWith(pollOptions: newOptions));
    }
  }

  void setDurationValue(int value) {
    if (state.durationUnit == DurationUnit.days && value > 5) {
      value = 5;
    }
    emit(state.copyWith(durationValue: value));
  }

  void setDurationUnit(DurationUnit unit) {
    int newValue = state.durationValue;

    switch (unit) {
      case DurationUnit.days:
        if (newValue > 5) newValue = 1;
        break;
      case DurationUnit.hours:
        if (newValue > 23) newValue = 1;
        break;
      case DurationUnit.minutes:
        if (newValue > 59) newValue = 30;
        break;
    }

    emit(state.copyWith(durationUnit: unit, durationValue: newValue));
  }

  // ===========================================================================
  // 🚀 PAYLAŞMA
  // ===========================================================================

  Future<void> createPost({String? quotedPostId}) async {
    // ✅ Guard clause - canPost kontrolü
    if (!state.canPost) return;

    List<String>? finalPollOptions;

    // Anket aktifse seçenekleri hazırla
    if (state.isPollActive) {
      finalPollOptions = state.pollOptions
          .where((opt) => opt.trim().isNotEmpty)
          .map((opt) => opt.trim())
          .toList();
    }

    emit(state.copyWith(status: CreatePostStatus.loading));

    try {
      await _createPostUseCase.call(
        CreatePostParams(
          content: state.content, // ✅ State'ten content alınıyor
          files: state.selectedFiles,
          isVideo: state.mediaType == MediaType.video,
          pollQuestion: state.isPollActive ? state.pollQuestion : null,
          pollOptions: finalPollOptions,
          pollDuration: state.isPollActive ? state.totalMinutes : null,
        ),
      );

      emit(state.copyWith(status: CreatePostStatus.success));
      emit(const CreatePostState()); // Formu sıfırla
    } on ServerException catch (e) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CreatePostStatus.failure,
        errorMessage: t.strings.general.error,
      ));
    }
  }
}