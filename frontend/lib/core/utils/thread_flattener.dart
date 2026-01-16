import 'package:super_app/features/social/domain/entities/flat_comment_item.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

class ThreadFlattener {
  /// Recursive ağacı alır, düz listeye (ListView uyumlu) çevirir.
  static List<FlatCommentItem> flatten(List<PostEntity> thread) {
    List<FlatCommentItem> flatList = [];

    for (var post in thread) {
      _recursiveFlatten(post, 0, flatList);
    }
    return flatList;
  }

  static void _recursiveFlatten(PostEntity post, int depth, List<FlatCommentItem> result) {
    result.add(FlatCommentItem(post: post, depth: depth));

    if (post.replies.isNotEmpty) {
      for (var reply in post.replies) {
        _recursiveFlatten(reply, depth + 1, result);
      }
    }
  }

  List<FlatCommentItem> flattenThread(List<dynamic> replies, int depth) {
    List<FlatCommentItem> flatList = [];

    for (var reply in replies) {
      flatList.add(FlatCommentItem(post: reply, depth: depth));

      if (reply['replies'] != null && (reply['replies'] as List).isNotEmpty) {
        flatList.addAll(flattenThread(reply['replies'], depth + 1));
      }
    }
    return flatList;
  }
}
