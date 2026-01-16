import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';


enum FeedStatus { initial, loading, success, failure }

class FeedState extends Equatable {
  final FeedStatus status;
  final List<PostEntity> posts;
  final bool hasReachedMax; // Tüm postlar bitti mi?
  final int page;
  final String? errorMessage;

  const FeedState({
    this.status = FeedStatus.initial,
    this.posts = const [],
    this.hasReachedMax = false,
    this.page = 1,
    this.errorMessage,
  });

  FeedState copyWith({
    FeedStatus? status,
    List<PostEntity>? posts,
    bool? hasReachedMax,
    int? page,
    String? errorMessage,
  }) {
    return FeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      page: page ?? this.page,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, posts, hasReachedMax, page, errorMessage];
}