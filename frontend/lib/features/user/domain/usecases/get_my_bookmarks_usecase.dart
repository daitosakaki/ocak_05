import 'package:equatable/equatable.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

class GetMyBookmarksUseCase implements UseCase<List<PostEntity>, GetMyBookmarksParams> {
  final UserRepository repository;

  GetMyBookmarksUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(GetMyBookmarksParams params) async {
    return await repository.getMyBookmarks(
      page: params.page,
      limit: params.limit,
    );
  }
}

class GetMyBookmarksParams extends Equatable {
  final int page;
  final int limit;

  const GetMyBookmarksParams({
    required this.page,
    required this.limit,
  });

  @override
  List<Object> get props => [page, limit];
}