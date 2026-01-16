import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class GetMainFeedUseCase implements UseCase<List<PostEntity>, GetMainFeedParams> {
  final PostRepository repository;

  GetMainFeedUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(GetMainFeedParams params) async {
    return await repository.getFeed(page: params.page, limit: params.limit);
  }
}

class GetMainFeedParams {
  final int page;
  final int limit;
  const GetMainFeedParams({required this.page, required this.limit});
}