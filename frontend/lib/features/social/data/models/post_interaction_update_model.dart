import 'package:super_app/features/social/domain/entities/post_interaction_update.dart';
import 'package:super_app/features/social/data/models/post_stats_model.dart';
import 'package:super_app/features/social/data/models/attachment_model.dart'; // YENİ IMPORT

class PostInteractionUpdateModel extends PostInteractionUpdate {
  const PostInteractionUpdateModel({super.stats, super.myVote, super.isReposted, super.pollUpdate});

  factory PostInteractionUpdateModel.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('data') ? json['data'] : json;

    return PostInteractionUpdateModel(
      stats: data['stats'] != null ? PostStatsModel.fromJson(data['stats']) : null,

      myVote: data['myVote'] as String?,

      isReposted: data['isReposted'] as bool?,

      pollUpdate: data['pollUpdates'] != null ? AttachmentModel.fromJson(data['pollUpdates']) : null,
    );
  }
}
