import 'package:equatable/equatable.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

class GetPostThreadUseCase implements UseCase<List<PostEntity>, GetPostThreadParams> {
  final PostRepository repository;

  GetPostThreadUseCase(this.repository);

  @override
  Future<List<PostEntity>> call(GetPostThreadParams params) async {
    return await repository.getPostThread(params.postId);
  }
}

class GetPostThreadParams extends Equatable {
  final String postId;

  const GetPostThreadParams({required this.postId});

  @override
  List<Object?> get props => [postId];
}
