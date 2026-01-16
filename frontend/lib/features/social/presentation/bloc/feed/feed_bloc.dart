import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/domain/usecases/get_main_feed_usecase.dart';
import '../../../../../../core/error/exceptions.dart';
import 'feed_event.dart';
import 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final GetMainFeedUseCase _getMainFeedUseCase;

  FeedBloc({required GetMainFeedUseCase getMainFeedUseCase}) : _getMainFeedUseCase = getMainFeedUseCase, super(const FeedState()) {
    on<FeedLoadEvent>(_onFeedLoad);
    on<FeedLoadMoreEvent>(_onFeedLoadMore);
    on<FeedPostUpdatedEvent>(_onPostUpdated);
  }

  /// 🚀 İlk Yükleme veya Yenileme
  Future<void> _onFeedLoad(FeedLoadEvent event, Emitter<FeedState> emit) async {
    // Eğer refresh değilse ve zaten yükleniyorsa işlem yapma
    if (!event.isRefresh && state.status == FeedStatus.loading) return;

    emit(
      state.copyWith(
        status: FeedStatus.loading,
        // Refresh yapılıyorsa listeyi temizlemeden loading gösterebiliriz,
        // ama tamamen sıfırdan çekiyorsak temizlemek daha iyidir.
        posts: state.posts,
        page: 1,
        hasReachedMax: false,
        errorMessage: null,
      ),
    );

    try {
      final posts = await _getMainFeedUseCase.call(const GetMainFeedParams(page: 1, limit: 10));

      emit(
        state.copyWith(
          status: FeedStatus.success,
          posts: posts,
          hasReachedMax: posts.length < 10, // Limit 10 ise ve 9 geldiyse bitmiştir
          page: 1,
        ),
      );
    } on ServerException catch (e) {
      emit(state.copyWith(status: FeedStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: FeedStatus.failure, errorMessage: t.strings.general.error));
    }
  }

  /// 🔄 Sayfalama (Pagination)
  Future<void> _onFeedLoadMore(FeedLoadMoreEvent event, Emitter<FeedState> emit) async {
    // Zaten son sayfadaysak veya şu an yükleme yapılıyorsa dur
    if (state.hasReachedMax || state.status == FeedStatus.loading) return;

    try {
      final nextPage = state.page + 1;

      final newPosts = await _getMainFeedUseCase.call(GetMainFeedParams(page: nextPage, limit: 10));

      if (newPosts.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(posts: List.of(state.posts)..addAll(newPosts), page: nextPage, hasReachedMax: newPosts.length < 10));
      }
    } catch (_) {
      // Pagination hatasında kullanıcı akışını bozmamak için sessiz kalabiliriz
      // veya UI'da küçük bir snackbar tetiklemek için özel bir status ekleyebiliriz.
      emit(state.copyWith(status: FeedStatus.failure, errorMessage: "Yükleme sırasında bir hata oluştu. Lütfen tekrar deneyin."));
    }
  }

  void _onPostUpdated(FeedPostUpdatedEvent event, Emitter<FeedState> emit) {
    // Listede güncellenen postun indeksini buluyoruz (ID'ye göre)
    // Not: PostEntity içinde 'id' alanı olduğunu varsayıyoruz.
    final updatedPosts = state.posts.map((post) {
      return post.id == event.updatedPost.id ? event.updatedPost : post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));
  }
}
