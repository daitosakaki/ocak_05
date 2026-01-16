import 'package:equatable/equatable.dart';

abstract class PostDetailEvent extends Equatable {
  const PostDetailEvent();

  @override
  List<Object> get props => [];
}

/// Sayfa ilk açıldığında tetiklenir.
class LoadPostDetailEvent extends PostDetailEvent {
  final String postId;

  const LoadPostDetailEvent({required this.postId});

  @override
  List<Object> get props => [postId];
}

/// Kullanıcı aşağı kaydırdıkça daha fazla yorum yüklemek için (Pagination)
class LoadMoreRepliesEvent extends PostDetailEvent {
  const LoadMoreRepliesEvent();
}

/// Yeni yorum gönderme
class SendReplyEvent extends PostDetailEvent {
  final String content;

  const SendReplyEvent(this.content);

  @override
  List<Object> get props => [content];
}

/// YENİ: Reddit tarzı ağaç yapısını yükler
class GetPostThreadEvent extends PostDetailEvent {
  final String postId;

  const GetPostThreadEvent(this.postId);

  @override
  List<Object> get props => [postId];
}
