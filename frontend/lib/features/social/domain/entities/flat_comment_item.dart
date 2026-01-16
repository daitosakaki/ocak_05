import 'package:super_app/features/social/domain/entities/post_entity.dart';

/// Düzleştirilmiş listedeki her bir satırı temsil eder.
class FlatCommentItem {
  final PostEntity post;
  final int depth; // Girinti seviyesi (0: Ana post, 1: Yorum, 2: Yanıt...)

  FlatCommentItem({required this.post, required this.depth});
}