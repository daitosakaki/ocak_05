import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

// --- EVENT ---
abstract class BookmarksEvent extends Equatable {
  const BookmarksEvent();
  @override
  List<Object> get props => [];
}

class LoadBookmarks extends BookmarksEvent {
  final bool refresh;
  const LoadBookmarks({this.refresh = false});
}

class LoadMoreBookmarks extends BookmarksEvent {}

// --- STATE ---
enum BookmarksStatus { initial, loading, loaded, error }

class BookmarksState extends Equatable {
  final BookmarksStatus status;
  final List<PostEntity> posts;
  final bool hasReachedMax;
  final String errorMessage;

  const BookmarksState({
    this.status = BookmarksStatus.initial,
    this.posts = const [],
    this.hasReachedMax = false,
    this.errorMessage = '',
  });

  BookmarksState copyWith({
    BookmarksStatus? status,
    List<PostEntity>? posts,
    bool? hasReachedMax,
    String? errorMessage,
  }) {
    return BookmarksState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object> get props => [status, posts, hasReachedMax, errorMessage];
}

// --- BLOC ---
class BookmarksBloc extends Bloc<BookmarksEvent, BookmarksState> {
  final UserRepository userRepository;
  int _page = 1;
  final int _limit = 10;

  BookmarksBloc({required this.userRepository}) : super(const BookmarksState()) {
    on<LoadBookmarks>(_onLoadBookmarks);
    on<LoadMoreBookmarks>(_onLoadMoreBookmarks);
  }

  Future<void> _onLoadBookmarks(LoadBookmarks event, Emitter<BookmarksState> emit) async {
    if (event.refresh) {
      _page = 1;
      emit(state.copyWith(status: BookmarksStatus.loading, hasReachedMax: false, posts: []));
    } else {
      emit(state.copyWith(status: BookmarksStatus.loading));
    }

    try {
      final posts = await userRepository.getMyBookmarks(page: _page, limit: _limit);
      emit(state.copyWith(
        status: BookmarksStatus.loaded,
        posts: posts,
        hasReachedMax: posts.length < _limit,
      ));
    } catch (e) {
      emit(state.copyWith(status: BookmarksStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadMoreBookmarks(LoadMoreBookmarks event, Emitter<BookmarksState> emit) async {
    if (state.hasReachedMax || state.status == BookmarksStatus.loading) return;

    try {
      _page++;
      final posts = await userRepository.getMyBookmarks(page: _page, limit: _limit);
      if (posts.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(
          posts: List.of(state.posts)..addAll(posts),
          hasReachedMax: posts.length < _limit,
        ));
      }
    } catch (e) {
      // Sayfalama hatasında state'i error yapmaya gerek yok, sadece yükleyemedik
      _page--;
    }
  }
}