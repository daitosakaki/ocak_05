import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

abstract class PostItemState extends Equatable {
  final PostEntity post;

  const PostItemState(this.post);

  @override
  List<Object?> get props => [post];
}

class PostItemInitial extends PostItemState {
  const PostItemInitial(super.post);
}

class PostItemUpdating extends PostItemState {
  const PostItemUpdating(super.post);
}

class PostItemDeleted extends PostItemState {
  const PostItemDeleted(super.post);
}

class PostItemError extends PostItemState {
  final String message;

  const PostItemError(super.post, this.message);

  @override
  List<Object?> get props => [post, message];
}