import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_entity.dart';

class SearchPostsUseCase
    implements UseCase<List<PostEntity>, SearchPostsParams> {
  final PostRepository repository;

  SearchPostsUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(SearchPostsParams params) async {
    return await repository.searchPosts(
      query: params.query,
      page: params.page,
      limit: params.limit,
    );
  }
}

class SearchPostsParams extends Equatable {
  final String query;
  final int page;
  final int limit;

  const SearchPostsParams({
    required this.query,
    this.page = 1,
    this.limit = 20,
  });

  @override
  List<Object> get props => [query, page, limit];
}
