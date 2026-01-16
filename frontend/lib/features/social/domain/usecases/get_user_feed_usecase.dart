// Bir kullanıcının profilindeki gönderileri çeker.

import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_entity.dart';

class GetUserFeedUseCase implements UseCase<List<PostEntity>, GetUserFeedParams> {
  final PostRepository repository;

  GetUserFeedUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(GetUserFeedParams params) async {
    return await repository.getUserPosts(
      userId: params.userId,
      page: params.page,
      limit: params.limit,
    );
  }
}

class GetUserFeedParams extends Equatable {
  final String userId;
  final int page;
  final int limit;

  const GetUserFeedParams({
    required this.userId,
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object> get props => [userId, page, limit];
}