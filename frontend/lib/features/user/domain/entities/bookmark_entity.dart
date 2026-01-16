import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

class BookmarkEntity extends Equatable {
  final String id;
  final PostEntity post;
  final DateTime createdAt;

  const BookmarkEntity({
    required this.id,
    required this.post,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, post, createdAt];
}