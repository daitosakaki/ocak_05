import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/utils/encryption_service.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/conversation_model.dart';

abstract class ChatListState {}
class ChatListInitial extends ChatListState {}
class ChatListLoading extends ChatListState {}
class ChatListLoaded extends ChatListState {
  final List<ConversationModel> conversations;
  ChatListLoaded(this.conversations);
}
class ChatListError extends ChatListState {
  final String message;
  ChatListError(this.message);
}

class ChatListCubit extends Cubit<ChatListState> {
  final ChatRemoteDataSource _repository;
  final String _currentUserId;

  ChatListCubit({
    required ChatRemoteDataSource repository,
    required String currentUserId,
  }) : _repository = repository,
        _currentUserId = currentUserId,
        super(ChatListInitial()) {
    loadConversations();
  }

  Future<void> loadConversations() async {
    emit(ChatListLoading());
    try {
      final conversations = await _repository.getMyConversations(_currentUserId);

      // Listeyi gezip son mesajları çözüyoruz
      final decryptedConversations = await Future.wait(conversations.map((conv) async {
        if (conv.lastMessage == null) return conv;

        // Anahtar seçimi: Mesaj bendense hedefin anahtarı, onlarsa gönderenin anahtarı
        String keyToUse = conv.lastMessage!.isMe ? conv.targetUserPublicKey : conv.lastMessage!.senderPublicKey;

        // Eğer key boşsa (eski veri veya populate hatası), hedefin key'ini dene
        if(keyToUse.isEmpty) keyToUse = conv.targetUserPublicKey;

        final decryptedContent = await EncryptionService.decryptMessage(
            conv.lastMessage!.content,
            keyToUse
        );

        return conv.copyWith(
            lastMessage: conv.lastMessage!.copyWith(content: decryptedContent)
        );
      }));

      emit(ChatListLoaded(decryptedConversations));
    } catch (e) {
      emit(ChatListError("Sohbetler yüklenemedi: $e"));
    }
  }

  // createChat artık String değil ConversationModel dönüyor
  Future<ConversationModel?> createChat(String targetUserId) async {
    try {
      // startConversation artık tüm modeli dönüyor
      final conversation = await _repository.startConversation(targetUserId, _currentUserId);

      loadConversations(); // Listeyi güncelle
      return conversation; // Modeli UI'ya gönder
    } catch (e) {
      return null;
    }
  }
}