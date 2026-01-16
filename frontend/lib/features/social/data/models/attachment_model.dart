import 'package:super_app/features/social/domain/entities/attachment_entity.dart';

class AttachmentModel extends AttachmentEntity {
  const AttachmentModel({required super.type, super.url, super.aspectRatio, super.pollQuestion, super.pollOptions, super.pollTotalVotes, super.votedOptionId, super.pollEndsAt});

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      type: _mapStringToType(json['type']),
      url: json['url'] as String?,
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble(),

      pollQuestion: json['pollQuestion'] as String?,
      pollOptions: json['pollOptions'] != null ? (json['pollOptions'] as List).map((e) => PollOptionModel.fromJson(e)).toList() : null,

      pollTotalVotes: (json['pollTotalVotes'] as num?)?.toInt(),
      votedOptionId: json['votedOptionId'] as String?,
      pollEndsAt: json['pollEndsAt'] != null ? DateTime.tryParse(json['pollEndsAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': _mapTypeToString(type),
      'url': url,
      'aspectRatio': aspectRatio,
      'pollOptions': pollOptions?.map((e) => (e as PollOptionModel).toJson()).toList(),
      'pollTotalVotes': pollTotalVotes,
      'votedOptionId': votedOptionId,
    };
  }

  static AttachmentType _mapStringToType(String? type) {
    switch (type) {
      case 'Image':
        return AttachmentType.image;
      case 'Video':
        return AttachmentType.video;
      case 'Poll':
        return AttachmentType.poll;
      case 'Audio':
        return AttachmentType.audio;
      default:
        return AttachmentType.image;
    }
  }

  static String _mapTypeToString(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return 'Image';
      case AttachmentType.video:
        return 'Video';
      case AttachmentType.poll:
        return 'Poll';
      case AttachmentType.audio:
        return 'Audio';
    }
  }
}

// Anket Seçenekleri Modeli
class PollOptionModel extends PollOptionEntity {
  const PollOptionModel({required super.id, required super.text, required super.voteCount});

  factory PollOptionModel.fromJson(Map<String, dynamic> json) {
    return PollOptionModel(id: (json['id'] ?? json['_id'] ?? '').toString(), text: json['text'] as String? ?? '', voteCount: (json['voteCount'] as num?)?.toInt() ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'text': text, 'voteCount': voteCount};
  }
}
