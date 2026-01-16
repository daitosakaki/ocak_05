import 'package:equatable/equatable.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/trending_topic_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

// UseCase artık List<TrendingTopicEntity> döndürüyor
class GetTrendingHashtagsUseCase implements UseCase<List<TrendingTopicEntity>, NoParams> {
  final PostRepository repository;

  GetTrendingHashtagsUseCase(this.repository);

  @override
  Future<List<TrendingTopicEntity>> call(NoParams params) async {
    // Repository'den gelen veriyi direkt döndürüyoruz
    return await repository.getTrendingHashtags();
  }
}

// Parametre gerekmediği için NoParams kullanıyoruz (core/usecase/usecase.dart içinde tanımlı olmalı)
// Eğer tanımlı değilse aşağıya ekleyebilirsin:
class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}