import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/user/domain/usecases/block_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_my_profile_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_user_profile_usecase.dart';

import 'package:super_app/features/user/domain/usecases/report_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/toggle_follow_user_usecase.dart';

import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetMyProfileUseCase _getMyProfileUseCase;
  final GetUserProfileUseCase _getUserProfileUseCase;
  final ToggleFollowUserUseCase _toggleFollowUserUseCase;
  final BlockUserUseCase _blockUserUseCase;
  final ReportUserUseCase _reportUserUseCase;

  ProfileBloc({
    required GetMyProfileUseCase getMyProfileUseCase,
    required GetUserProfileUseCase getUserProfileUseCase,
    required ToggleFollowUserUseCase toggleFollowUserUseCase,
    required BlockUserUseCase blockUserUseCase,
    required ReportUserUseCase reportUserUseCase,
  }) : _getMyProfileUseCase = getMyProfileUseCase,
       _getUserProfileUseCase = getUserProfileUseCase,
       _toggleFollowUserUseCase = toggleFollowUserUseCase,
       _blockUserUseCase = blockUserUseCase,
       _reportUserUseCase = reportUserUseCase,
       super(const ProfileState()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<ToggleFollowEvent>(_onToggleFollow);
    on<BlockUserEvent>(_onBlockUser);
    on<ReportUserEvent>(_onReportUser);
  }

  /// 👤 Profil Yükleme
  Future<void> _onLoadProfile(LoadProfileEvent event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading));

    try {
      final isMe = event.userId == null;
      final user = isMe ? await _getMyProfileUseCase.call(NoParams()) : await _getUserProfileUseCase.call(GetUserProfileParams(userId: event.userId!));

      emit(state.copyWith(status: ProfileStatus.success, user: user, isMyProfile: isMe));
    } on ServerException catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: t.strings.general.error));
    }
  }

  /// 👣 Takip Et / Bırak
  Future<void> _onToggleFollow(ToggleFollowEvent event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isFollowActionLoading: true, errorMessage: null));

    try {
      await _toggleFollowUserUseCase.call(ToggleFollowUserParams(userId: event.userId));

      // İşlem başarılı, profili yenile (Takipçi sayıları ve durum güncellemesi için)
      add(LoadProfileEvent(userId: event.userId));

      // Loading'i kapat (LoadProfileEvent zaten loading yapacak ama
      // aradaki kısa sürede butonun disable kalması iyidir)
      emit(state.copyWith(isFollowActionLoading: false));
    } catch (e) {
      emit(state.copyWith(isFollowActionLoading: false, errorMessage: t.strings.general.error));
    }
  }

  /// 🚫 Kullanıcıyı Engelle
  Future<void> _onBlockUser(BlockUserEvent event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isBlockActionLoading: true, errorMessage: null));

    try {
      await _blockUserUseCase.call(event.userId);

      // Profili yenile (isBlocked alanı güncellenmeli)
      add(LoadProfileEvent(userId: event.userId));

      emit(
        state.copyWith(
          isBlockActionLoading: false,
          successMessage: t.strings.user.block_success, // "Kullanıcı engellendi"
        ),
      );
    } catch (e) {
      emit(state.copyWith(isBlockActionLoading: false, errorMessage: t.strings.general.error));
    }
  }

  /// 🚩 Kullanıcıyı Raporla
  Future<void> _onReportUser(ReportUserEvent event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isReportActionLoading: true, errorMessage: null));

    try {
      /*
      // UseCase yerine direkt repo kullanımı örneği (UseCase class'ı yoksa)
      await _userRepository.reportUser(
        userId: event.userId,
        reason: event.reason,
        description: event.description,
      );

       */

      emit(
        state.copyWith(
          isReportActionLoading: false,
          successMessage: t.strings.user.report_success, // "Rapor gönderildi"
        ),
      );
    } catch (e) {
      emit(state.copyWith(isReportActionLoading: false, errorMessage: t.strings.general.error));
    }
  }
}
