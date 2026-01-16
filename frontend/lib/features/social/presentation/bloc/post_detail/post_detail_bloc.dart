import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/usecases/get_post_detail_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_post_replies_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_post_thread_usecase.dart';
import 'package:super_app/features/social/domain/usecases/reply_to_post_usecase.dart';
import 'post_detail_event.dart';
import 'post_detail_state.dart';

class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  final GetPostDetailUseCase _getPostDetailUseCase;
  final GetPostRepliesUseCase _getPostRepliesUseCase;
  final ReplyToPostUseCase _replyToPostUseCase;
  final GetPostThreadUseCase _getPostThreadUseCase;

  static const int _pageSize = 10;

  // Thread sayfasında kullanmak için postId'yi saklayalım
  String? _currentPostId;

  PostDetailBloc({
    required GetPostDetailUseCase getPostDetailUseCase,
    required GetPostRepliesUseCase getPostRepliesUseCase,
    required ReplyToPostUseCase replyToPostUseCase,
    required GetPostThreadUseCase getPostThreadUseCase,
  }) : _getPostDetailUseCase = getPostDetailUseCase,
        _getPostRepliesUseCase = getPostRepliesUseCase,
        _replyToPostUseCase = replyToPostUseCase,
        _getPostThreadUseCase = getPostThreadUseCase,

        super(const PostDetailState()) {
    on<LoadPostDetailEvent>(_onLoadPostDetail);
    on<LoadMoreRepliesEvent>(_onLoadMoreReplies);
    on<SendReplyEvent>(_onSendReply);
    on<GetPostThreadEvent>(_onGetPostThread);
  }

  Future<void> _onLoadPostDetail(LoadPostDetailEvent event, Emitter<PostDetailState> emit) async {
    _currentPostId = event.postId;
    emit(state.copyWith(status: PostDetailStatus.loading));

    try {
      final results = await Future.wait([
        _getPostDetailUseCase.call(GetPostDetailParams(postId: event.postId)),
        _getPostRepliesUseCase.call(GetPostRepliesParams(postId: event.postId, page: 1)),
      ]);

      final post = results[0] as PostEntity;
      final replies = results[1] as List<PostEntity>;

      emit(
        state.copyWith(
          status: PostDetailStatus.success,
          post: post,
          replies: replies,
          currentPage: 1,
          hasReachedMaxReplies: replies.length < _pageSize,
          errorMessage: null,
        ),
      );
    } on ServerException catch (e) {
      emit(state.copyWith(status: PostDetailStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: PostDetailStatus.failure, errorMessage: t.strings.general.error));
    }
  }

  Future<void> _onLoadMoreReplies(LoadMoreRepliesEvent event, Emitter<PostDetailState> emit) async {
    if (state.hasReachedMaxReplies || state.post == null) return;

    try {
      final nextPage = state.currentPage + 1;

      final newReplies = await _getPostRepliesUseCase.call(GetPostRepliesParams(postId: state.post!.id, page: nextPage));

      if (newReplies.isEmpty) {
        emit(state.copyWith(hasReachedMaxReplies: true));
      } else {
        emit(state.copyWith(replies: List.of(state.replies)..addAll(newReplies), currentPage: nextPage, hasReachedMaxReplies: newReplies.length < _pageSize));
      }
    } catch (_) {
      // Pagination hatası sessiz
    }
  }

  Future<void> _onSendReply(SendReplyEvent event, Emitter<PostDetailState> emit) async {
    print('🔍 DEBUG: _onSendReply başladı');
    print('🔍 DEBUG: state type = ${state.runtimeType}');

    if (state.replyStatus == ReplyStatus.sending) {
      print('⚠️ DEBUG: Zaten gönderiliyor, iptal ediliyor');
      return;
    }

    print('🔍 DEBUG: Sending durumuna geçiliyor...');
    emit(
      state.copyWith(
        replyStatus: ReplyStatus.sending,
        replyErrorMessage: null,
      ),
    );

    try {
      // Post ID'yi güvenli şekilde al
      String? postId;

      if (state.post != null) {
        postId = state.post?.id;
        print('🔍 DEBUG: postId state.post\'tan alındı: $postId');
      } else if (_currentPostId != null) {
        postId = _currentPostId;
        print('🔍 DEBUG: postId _currentPostId\'dan alındı: $postId');
      }

      print('🔍 DEBUG: Final postId = $postId');
      print('🔍 DEBUG: content = ${event.content}');

      if (postId == null || postId.isEmpty) {
        throw Exception("Post ID bulunamadı");
      }

      print('🔍 DEBUG: UseCase çağrılıyor...');
      final newReply = await _replyToPostUseCase.call(
          postId: postId,
          content: event.content
      );

      print('✅ DEBUG: Reply başarılı, newReply.id = ${newReply.id}');

      // Thread sayfasındaysa listeyi güncellemeye gerek yok (refresh yapılacak)
      if (state is PostThreadLoaded) {
        print('🔍 DEBUG: PostThreadLoaded için success emit ediliyor');
        final threadState = state as PostThreadLoaded;
        emit(PostThreadLoaded(
          threadState.threadTree,
          replyStatus: ReplyStatus.success,
        ));
      } else {
        print('🔍 DEBUG: Normal state için success + liste güncelleme');
        final updatedReplies = List<PostEntity>.from(state.replies)..add(newReply);
        emit(state.copyWith(replyStatus: ReplyStatus.success, replies: updatedReplies));
      }

      print('🔍 DEBUG: Initial durumuna döndürülüyor');
      if (state is PostThreadLoaded) {
        final threadState = state as PostThreadLoaded;
        emit(PostThreadLoaded(
          threadState.threadTree,
          replyStatus: ReplyStatus.initial,
        ));
      } else {
        emit(state.copyWith(replyStatus: ReplyStatus.initial));
      }
    } catch (e, stackTrace) {
      print('❌ DEBUG: Reply hatası = $e');
      print('❌ DEBUG: Stack trace = $stackTrace');

      if (state is PostThreadLoaded) {
        final threadState = state as PostThreadLoaded;
        emit(PostThreadLoaded(
          threadState.threadTree,
          replyStatus: ReplyStatus.failure,
          replyErrorMessage: "Yorum gönderilemedi: ${e.toString()}",
        ));
        emit(PostThreadLoaded(
          threadState.threadTree,
          replyStatus: ReplyStatus.initial,
        ));
      } else {
        emit(
          state.copyWith(
            replyStatus: ReplyStatus.failure,
            replyErrorMessage: "Yorum gönderilemedi: ${e.toString()}",
          ),
        );
        emit(state.copyWith(replyStatus: ReplyStatus.initial));
      }
    }
  }

  Future<void> _onGetPostThread(GetPostThreadEvent event, Emitter<PostDetailState> emit) async {
    _currentPostId = event.postId;
    emit(PostDetailLoading());
    try {
      final threadTree = await _getPostThreadUseCase.call(GetPostThreadParams(postId: event.postId));
      emit(PostThreadLoaded(threadTree));
    } catch (e) {
      emit(PostDetailError(e.toString()));
    }
  }
}