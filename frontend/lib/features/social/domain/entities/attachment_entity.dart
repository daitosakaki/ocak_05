import 'package:equatable/equatable.dart';

enum AttachmentType { image, video, audio, poll }

class AttachmentEntity extends Equatable {
  final AttachmentType type;
  final String? url;
  final double? aspectRatio;

  final String? pollQuestion;
  final List<PollOptionEntity>? pollOptions;
  final int? pollTotalVotes;
  final String? votedOptionId;
  final DateTime? pollEndsAt;

  const AttachmentEntity({required this.type, this.url, this.aspectRatio, this.pollQuestion, this.pollOptions, this.pollTotalVotes, this.votedOptionId, this.pollEndsAt});

  /// Anket süresi doldu mu kontrolü (UI optimizasyonu)
  bool get isPollExpired {
    if (type != AttachmentType.poll || pollEndsAt == null) return false;
    return DateTime.now().isAfter(pollEndsAt!);
  }

  // Optimistik güncellemeler için copyWith
  AttachmentEntity copyWith({
    AttachmentType? type,
    String? url,
    double? aspectRatio,
    String? pollQuestion,
    List<PollOptionEntity>? pollOptions,
    int? pollTotalVotes,
    String? votedOptionId,
    DateTime? pollEndsAt,
  }) {
    return AttachmentEntity(
      type: type ?? this.type,
      url: url ?? this.url,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      pollQuestion: pollQuestion ?? this.pollQuestion,
      pollOptions: pollOptions ?? this.pollOptions,
      pollTotalVotes: pollTotalVotes ?? this.pollTotalVotes,
      votedOptionId: votedOptionId ?? this.votedOptionId,
      pollEndsAt: pollEndsAt ?? this.pollEndsAt,
    );
  }

  @override
  List<Object?> get props => [type, url, aspectRatio, pollQuestion, pollOptions, pollTotalVotes, votedOptionId, pollEndsAt];
}

// Anket Seçenekleri
class PollOptionEntity extends Equatable {
  final String id;
  final String text;
  final int? voteCount;

  const PollOptionEntity({required this.id, required this.text, this.voteCount});

  PollOptionEntity copyWith({String? id, String? text, int? voteCount}) {
    return PollOptionEntity(id: id ?? this.id, text: text ?? this.text, voteCount: voteCount ?? this.voteCount);
  }

  @override
  List<Object?> get props => [id, text, voteCount];
}
