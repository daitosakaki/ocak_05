// lib/features/social/presentation/bloc/create_post/create_post_state.dart

part of 'create_post_cubit.dart';

enum CreatePostStatus { initial, loading, success, failure }

enum MediaType { none, image, video }

class CreatePostState extends Equatable {
  final CreatePostStatus status;
  final List<File> selectedFiles;
  final MediaType mediaType;
  final String? errorMessage;
  final String content; // ✅ Content state'e eklendi

  // --- ANKET DATASI ---
  final bool isPollActive;
  final String pollQuestion;
  final List<String> pollOptions;

  // Anket Süresi
  final int durationValue;
  final DurationUnit durationUnit;

  const CreatePostState({
    this.status = CreatePostStatus.initial,
    this.selectedFiles = const [],
    this.mediaType = MediaType.none,
    this.errorMessage,
    this.content = '', // ✅ Default boş string
    this.isPollActive = false,
    this.pollQuestion = '',
    this.pollOptions = const ['', ''],
    this.durationValue = 1,
    this.durationUnit = DurationUnit.days,
  });

  // ✅ CANPOST GETTER - Business Logic burada!
  bool get canPost {
    // Loading sırasında gönderme
    if (status == CreatePostStatus.loading) return false;

    // Metin var mı?
    final hasContent = content.trim().isNotEmpty;

    // Medya var mı?
    final hasMedia = selectedFiles.isNotEmpty;

    // Geçerli anket var mı?
    final hasValidPoll = isPollActive && _isPollValid;

    return hasContent || hasMedia || hasValidPoll;
  }

  // ✅ Poll validasyonunu private helper'a taşıdık
  bool get _isPollValid {
    if (pollQuestion.trim().isEmpty) return false;

    final filledOptions = pollOptions
        .where((opt) => opt.trim().isNotEmpty)
        .map((opt) => opt.trim())
        .toList();

    if (filledOptions.length < 2) return false;

    final uniqueOptions = filledOptions.toSet();
    return uniqueOptions.length == filledOptions.length;
  }

  // Backend'e gidecek toplam dakikayı hesaplayan GETTER
  int get totalMinutes => DateUtilsHelper.convertToMinutes(
    durationValue,
    durationUnit,
  );

  bool get isPoll => isPollActive;

  // ✅ isValid getter kaldırıldı, canPost kullanılıyor

  CreatePostState copyWith({
    CreatePostStatus? status,
    List<File>? selectedFiles,
    MediaType? mediaType,
    String? errorMessage,
    String? content, // ✅ Content eklendi
    bool? isPollActive,
    String? pollQuestion,
    List<String>? pollOptions,
    int? durationValue,
    DurationUnit? durationUnit,
  }) {
    return CreatePostState(
      status: status ?? this.status,
      selectedFiles: selectedFiles ?? this.selectedFiles,
      mediaType: mediaType ?? this.mediaType,
      errorMessage: errorMessage,
      content: content ?? this.content, // ✅ Content eklendi
      isPollActive: isPollActive ?? this.isPollActive,
      pollQuestion: pollQuestion ?? this.pollQuestion,
      pollOptions: pollOptions ?? this.pollOptions,
      durationValue: durationValue ?? this.durationValue,
      durationUnit: durationUnit ?? this.durationUnit,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedFiles,
    mediaType,
    errorMessage,
    content, // ✅ Props'a eklendi
    isPollActive,
    pollQuestion,
    pollOptions,
    durationValue,
    durationUnit,
  ];
}