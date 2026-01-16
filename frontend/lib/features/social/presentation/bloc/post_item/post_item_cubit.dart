import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/domain/entities/attachment_entity.dart';
import 'package:super_app/features/social/domain/usecases/toggle_vote_usecase.dart';
import 'package:super_app/features/social/domain/usecases/vote_poll_usecase.dart';
import 'package:super_app/features/social/domain/usecases/repost_usecase.dart';
import 'package:super_app/features/social/domain/usecases/delete_post_usecase.dart';
import 'package:super_app/features/user/domain/usecases/toggle_bookmark_usecase.dart';
import 'post_item_state.dart';

class PostItemCubit extends Cubit<PostItemState> {
  final ToggleVoteUseCase _toggleVoteUseCase;
  final VotePollUseCase? _votePollUseCase;
  final RepostUseCase? _repostUseCase;
  final ToggleBookmarkUseCase? _toggleBookmarkUseCase;
  final DeletePostUseCase? _deletePostUseCase;

  PostItemCubit({
    required PostEntity post,
    required ToggleVoteUseCase toggleVoteUseCase,
    VotePollUseCase? votePollUseCase,
    RepostUseCase? repostUseCase,
    ToggleBookmarkUseCase? toggleBookmarkUseCase,
    DeletePostUseCase? deletePostUseCase,
  }) : _toggleVoteUseCase = toggleVoteUseCase,
       _votePollUseCase = votePollUseCase,
       _repostUseCase = repostUseCase,
       _toggleBookmarkUseCase = toggleBookmarkUseCase,
       _deletePostUseCase = deletePostUseCase,
       super(PostItemInitial(post));

  // --- 1. LIKE / DISLIKE ---
  Future<void> toggleVote(String type) async {
    final currentPost = state.post;
    final optimisticPost = _calculateOptimisticVote(currentPost, type);
    emit(PostItemUpdating(optimisticPost));

    try {
      final update = await _toggleVoteUseCase({'postId': currentPost.id, 'type': type});
      _applyUpdate(update);
    } on DioException catch (e) {
      ServerException serverException = ServerException.fromDioException(e);
      emit(PostItemError(currentPost, serverException.message));
    } catch (e) {
      emit(PostItemError(currentPost, e.toString()));
    }
  }

  // --- 2. REPOST ---
  Future<void> toggleRepost() async {
    if (_repostUseCase == null) return;

    final currentPost = state.post;
    final optimisticPost = _calculateOptimisticRepost(currentPost);
    emit(PostItemUpdating(optimisticPost));

    try {
      final update = await _repostUseCase({'postId': currentPost.id, 'quoteText': null});
      _applyUpdate(update);
    } on DioException catch (e) {
      ServerException serverException = ServerException.fromDioException(e);
      emit(PostItemError(currentPost, serverException.message));
    } catch (e) {
      emit(PostItemError(currentPost, e.toString()));
    }
  }

  // --- 3. BOOKMARK (KAYDET) ---
  Future<void> toggleBookmark() async {
    if (_toggleBookmarkUseCase == null) return;

    final currentPost = state.post;
    final bool newBookmarkStatus = !currentPost.isBookmarked;
    final int newCount = currentPost.stats.bookmarksCount + (newBookmarkStatus ? 1 : -1);

    final optimisticPost = currentPost.copyWith(
      isBookmarked: newBookmarkStatus,
      stats: currentPost.stats.copyWith(bookmarksCount: newCount),
    );

    emit(PostItemUpdating(optimisticPost));

    try {
      await _toggleBookmarkUseCase(currentPost.id);
      emit(PostItemInitial(optimisticPost));
    } on DioException catch (e) {
      ServerException serverException = ServerException.fromDioException(e);
      emit(PostItemError(currentPost, serverException.message));
    } catch (e) {
      emit(PostItemError(currentPost, e.toString()));
    }
  }

  // --- 4. DELETE (SİL) ---
  Future<void> deletePost() async {
    if (_deletePostUseCase == null) return;

    final currentPost = state.post;
    emit(PostItemUpdating(currentPost));

    try {
      await _deletePostUseCase(currentPost.id);
      emit(PostItemDeleted(currentPost));
    } on DioException catch (e) {
      ServerException serverException = ServerException.fromDioException(e);
      emit(PostItemError(currentPost, serverException.message));
    } catch (e) {
      emit(PostItemError(currentPost, e.toString()));
    }
  }

  // --- 5. POLL VOTE (GÜNCELLENDİ) ---
  Future<void> votePoll(String optionId) async {
    if (_votePollUseCase == null) return;

    final currentPost = state.post;
    //emit(PostItemUpdating(originalPost));

    try {
      final update = await _votePollUseCase(postId: currentPost.id, optionId: optionId);
      _applyUpdate(update, votedOptionId: optionId);
    } on DioException catch (e) {
      ServerException serverException = ServerException.fromDioException(e);
      emit(PostItemError(currentPost, serverException.message));
    } catch (e) {
      emit(PostItemError(currentPost, e.toString()));
    }
  }

  // --- HELPER: Ortak Güncelleme (GÜNCELLENDİ) ---
  void _applyUpdate(PostInteractionUpdate update, {String? votedOptionId}) {
    var currentPost = state.post;

    if (update.stats != null) {
      currentPost = currentPost.copyWith(stats: update.stats);
    }

    if (update.myVote != null || (update.stats != null && update.myVote == null)) {
      currentPost = currentPost.copyWith(myVote: update.myVote, forceNullMyVote: update.myVote == null);
    }

    if (update.isReposted != null) {
      currentPost = currentPost.copyWith(isReposted: update.isReposted);
    }

    // --- ANKET GÜNCELLEME LOGIC'İ ---
    if (update.pollUpdate != null) {
      final newAttachments = currentPost.attachments.map((att) {
        if (att.type == AttachmentType.poll) {
          var updatedPoll = update.pollUpdate!;

          // Eğer fonksiyon çağrılırken votedOptionId verildiyse,
          // backend'den gelen verinin üzerine bunu yazıyoruz.
          if (votedOptionId != null) {
            updatedPoll = updatedPoll.copyWith(votedOptionId: votedOptionId);
          }

          return updatedPoll;
        }
        return att;
      }).toList();
      currentPost = currentPost.copyWith(attachments: newAttachments);
    }
    emit(PostItemInitial(currentPost));
  }

  // --- HELPERS (Optimistic Calc) ---
  PostEntity _calculateOptimisticVote(PostEntity post, String type) {
    final oldVote = post.myVote;
    String? newVote;
    int likeChange = 0;
    int dislikeChange = 0;

    if (oldVote == type) {
      newVote = null;
      if (type == 'like') likeChange = -1;
      if (type == 'dislike') dislikeChange = -1;
    } else {
      newVote = type;
      if (type == 'like') {
        likeChange = 1;
        if (oldVote == 'dislike') dislikeChange = -1;
      } else if (type == 'dislike') {
        dislikeChange = 1;
        if (oldVote == 'like') likeChange = -1;
      }
    }

    final newStats = post.stats.copyWith(likesCount: post.stats.likesCount + likeChange, dislikesCount: post.stats.dislikesCount + dislikeChange);

    return post.copyWith(myVote: newVote, forceNullMyVote: newVote == null, stats: newStats);
  }

  PostEntity _calculateOptimisticRepost(PostEntity post) {
    final bool isCurrentlyReposted = post.isReposted;
    final int change = isCurrentlyReposted ? -1 : 1;
    final newStats = post.stats.copyWith(repostsCount: post.stats.repostsCount + change);
    return post.copyWith(isReposted: !isCurrentlyReposted, stats: newStats);
  }
}
