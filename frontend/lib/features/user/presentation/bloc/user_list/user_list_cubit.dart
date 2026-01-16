import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/usecases/get_followers_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_followings_usecase.dart';

// Basit State
abstract class UserListState extends Equatable {
  const UserListState();

  @override
  List<Object?> get props => [];
}

class UserListInitial extends UserListState {}

class UserListLoading extends UserListState {}

class UserListLoaded extends UserListState {
  final List<UserEntity> users;
  final bool hasReachedMax;

  const UserListLoaded({required this.users, this.hasReachedMax = false});

  @override
  List<Object?> get props => [users, hasReachedMax];
}

class UserListFailure extends UserListState {
  final String message;

  const UserListFailure(this.message);

  @override
  List<Object?> get props => [message];
}

enum UserListType { followers, followings }

class UserListCubit extends Cubit<UserListState> {
  final GetFollowersUseCase _getFollowersUseCase;
  final GetFollowingsUseCase _getFollowingsUseCase;

  UserListCubit({required GetFollowersUseCase getFollowersUseCase, required GetFollowingsUseCase getFollowingsUseCase})
    : _getFollowersUseCase = getFollowersUseCase,
      _getFollowingsUseCase = getFollowingsUseCase,
      super(UserListInitial());

  int _page = 1;
  final int _limit = 20;
  bool _isFetching = false;
  final List<UserEntity> _users = [];

  Future<void> fetchUsers({required String userId, required UserListType type, bool refresh = false}) async {
    if (_isFetching) return;

    if (refresh) {
      _page = 1;
      _users.clear();
      emit(UserListLoading());
    } else if (state is UserListLoaded && (state as UserListLoaded).hasReachedMax) {
      return;
    }

    _isFetching = true;

    try {
      final params = UserListParams(userId: userId, page: _page, limit: _limit);

      final List<UserEntity> newUsers;
      if (type == UserListType.followers) {
        newUsers = await _getFollowersUseCase.call(params);
      } else {
        // getFollowingsUseCase'in de aynı params yapısını kullandığını varsayıyoruz
        // (get_followings_usecase.dart dosyasının import edildiğinden emin olun)
        newUsers = await _getFollowingsUseCase.call(params);
      }

      _isFetching = false;
      _users.addAll(newUsers);
      _page++;

      emit(UserListLoaded(users: List.from(_users), hasReachedMax: newUsers.length < _limit));
    } on ServerException catch (e) {
      _isFetching = false;
      emit(UserListFailure(e.message));
    } catch (e) {
      _isFetching = false;
      emit(const UserListFailure("Kullanıcı listesi alınamadı."));
    }
  }
}
