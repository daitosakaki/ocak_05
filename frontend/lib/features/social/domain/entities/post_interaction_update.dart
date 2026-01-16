import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/entities/attachment_entity.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';

class PostInteractionUpdate extends Equatable {
  final PostStatsEntity? stats;
  final String? myVote;
  final bool? isReposted;
  final AttachmentEntity? pollUpdate;

  const PostInteractionUpdate({
    this.stats,
    this.myVote,
    this.isReposted,
    this.pollUpdate,
  });

  @override
  List<Object?> get props => [stats, myVote, isReposted, pollUpdate];
}