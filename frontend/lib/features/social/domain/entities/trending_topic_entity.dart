import 'package:equatable/equatable.dart';

class TrendingTopicEntity extends Equatable {
  final String tag;
  final int count;

  const TrendingTopicEntity({required this.tag, required this.count});

  @override
  List<Object?> get props => [tag, count];
}