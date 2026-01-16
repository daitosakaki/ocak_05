import '../../domain/entities/trending_topic_entity.dart';

class TrendingTopicModel extends TrendingTopicEntity {
  const TrendingTopicModel({required super.tag, required super.count});

  factory TrendingTopicModel.fromJson(Map<String, dynamic> json) {
    return TrendingTopicModel(
      tag: json['tag'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}