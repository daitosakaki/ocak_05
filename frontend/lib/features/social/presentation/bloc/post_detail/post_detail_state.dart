import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

enum PostDetailStatus { initial, loading, success, failure }

enum ReplyStatus { initial, sending, success, failure }

class PostDetailInitial extends PostDetailState {}

class PostDetailLoading extends PostDetailState {}

class PostDetailState extends Equatable {
  final PostDetailStatus status;
  final PostEntity? post;
  final List<PostEntity> replies;
  final String? errorMessage;
  final String? replyErrorMessage;
  final bool hasReachedMaxReplies;
  final int currentPage;
  final ReplyStatus replyStatus;

  const PostDetailState({
    this.status = PostDetailStatus.initial,
    this.post,
    this.replies = const [],
    this.errorMessage,
    this.replyErrorMessage,
    this.hasReachedMaxReplies = false,
    this.currentPage = 1,
    this.replyStatus = ReplyStatus.initial,
  });

  PostDetailState copyWith({
    PostDetailStatus? status,
    PostEntity? post,
    List<PostEntity>? replies,
    String? errorMessage,
    String? replyErrorMessage,
    bool? hasReachedMaxReplies,
    int? currentPage,
    ReplyStatus? replyStatus,
  }) {
    return PostDetailState(
      status: status ?? this.status,
      post: post ?? this.post,
      replies: replies ?? this.replies,
      errorMessage: errorMessage,
      replyErrorMessage: replyErrorMessage,
      hasReachedMaxReplies: hasReachedMaxReplies ?? this.hasReachedMaxReplies,
      currentPage: currentPage ?? this.currentPage,
      replyStatus: replyStatus ?? this.replyStatus,
    );
  }

  @override
  List<Object?> get props => [status, post, replies, errorMessage, replyErrorMessage, hasReachedMaxReplies, currentPage, replyStatus];
}

/// YENİ: Thread (Ağaç) Görünümü
class PostThreadLoaded extends PostDetailState {
  final List<PostEntity> threadTree; // Root post ve recursive çocuklar

  const PostThreadLoaded(this.threadTree, {super.replyStatus, super.replyErrorMessage});

  @override
  PostThreadLoaded copyWith({
    List<PostEntity>? threadTree,
    ReplyStatus? replyStatus,
    String? replyErrorMessage,
    // Base class'tan gelenleri null olarak geçersiz kıl
    PostDetailStatus? status,
    PostEntity? post,
    List<PostEntity>? replies,
    String? errorMessage,
    bool? hasReachedMaxReplies,
    int? currentPage,
  }) {
    return PostThreadLoaded(threadTree ?? this.threadTree, replyStatus: replyStatus ?? this.replyStatus, replyErrorMessage: replyErrorMessage);
  }

  @override
  List<Object?> get props => [threadTree, replyStatus, replyErrorMessage];
}

class PostDetailError extends PostDetailState {
  final String message;

  const PostDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
