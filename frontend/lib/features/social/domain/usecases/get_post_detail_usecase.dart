// Tek bir gönderiyi ve altındaki yorumları (replies) getirir.
import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_entity.dart';

class GetPostDetailUseCase implements UseCase<PostEntity, GetPostDetailParams> {
  final PostRepository repository;

  GetPostDetailUseCase(this.repository);

  @override
  Future<PostEntity> call(GetPostDetailParams params) async {
    return await repository.getPostById(params.postId);
  }
}

class GetPostDetailParams extends Equatable {
  final String postId;

  const GetPostDetailParams({required this.postId});

  @override
  List<Object> get props => [postId];
}