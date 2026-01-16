import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_entity.dart';

class GetPostRepliesUseCase implements UseCase<List<PostEntity>, GetPostRepliesParams> {
  final PostRepository repository;

  GetPostRepliesUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(GetPostRepliesParams params) async {
    return await repository.getPostReplies(
      postId: params.postId,
      page: params.page,
      limit: params.limit,
    );
  }
}

class GetPostRepliesParams extends Equatable {
  final String postId;
  final int page;
  final int limit;

  const GetPostRepliesParams({
    required this.postId,
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object> get props => [postId, page, limit];
}