import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object> get props => [];
}

/// Sayfa ilk açıldığında veya "Yenile" (Pull-to-refresh) yapıldığında
class FeedLoadEvent extends FeedEvent {
  final bool isRefresh;
  const FeedLoadEvent({this.isRefresh = false});
}

/// Sayfanın sonuna gelindiğinde daha fazla veri çekmek için
class FeedLoadMoreEvent extends FeedEvent {}

class FeedPostUpdatedEvent extends FeedEvent {
  final PostEntity updatedPost;

  const FeedPostUpdatedEvent(this.updatedPost);

  @override
  List<Object> get props => [updatedPost];
}