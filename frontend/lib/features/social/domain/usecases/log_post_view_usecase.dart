// Gönderi görüntülendiğinde backend'e bildirir (PostView).
import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import '../../../../core/usecase/usecase.dart';

class LogPostViewUseCase implements UseCase<void, LogPostViewParams> {
  final PostRepository repository;

  LogPostViewUseCase(this.repository);

  @override
  Future<void> call(LogPostViewParams params) async {
    // Görüntülenme logları genellikle "Fire and Forget" mantığıyla çalışır.
    // Yani hata alsa bile kullanıcıya hata göstermeyiz, o yüzden try-catch buraya koyulabilir
    // veya Repository sessizce halleder.
    return await repository.logPostView(params.postId);
  }
}

class LogPostViewParams extends Equatable {
  final String postId;
  final int duration; // Saniye cinsinden
  final String? source; // 'feed', 'search', 'direct'

  const LogPostViewParams({
    required this.postId,
    required this.duration,
    this.source,
  });

  @override
  List<Object?> get props => [postId, duration, source];
}
