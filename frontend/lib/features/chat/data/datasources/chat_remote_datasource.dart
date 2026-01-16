import 'package:super_app/features/chat/data/models/conversation_model.dart';
import '../../../../core/network/dio_client.dart';
import '../models/message_model.dart';

class ChatRemoteDataSource {
  final DioClient _dioClient;

  ChatRemoteDataSource(this._dioClient);

  // 1. Sohbet Geçmişini Getir
  Future<List<MessageModel>> getMessages(String conversationId, String currentUserId) async {
    try {
      final response = await _dioClient.get('/chat/$conversationId/messages');
      final List data = response.data['data'];

      // Not: Şifre çözme işlemi (decrypt) burada DEĞİL, Cubit içinde yapılacak.
      // Burası sadece veriyi taşır.
      return data.map((e) => MessageModel.fromJson(e, currentUserId)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // 2. Mesaj Gönder
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String text,
    required String type,
    required String currentUserId,
    String? targetUserId,
  }) async {
    try {
      final response = await _dioClient.post('/chat/message', data: {
        'conversationId': conversationId,
        'content': text,
        'type': type,
        'targetUserId': targetUserId,
      });

      // Backend'den dönen veriyi modele çevir
      return MessageModel(
        id: response.data['data']['_id'],
        conversationId: conversationId,
        senderId: currentUserId,
        content: text,
        type: type,
        createdAt: DateTime.now(),
        isMe: true,
        senderPublicKey: '', // Kendi mesajımız olduğu için boş bırakabiliriz
      );
    } catch (e) {
      rethrow;
    }
  }

  // 3. Sohbet Listemi Getir
  Future<List<ConversationModel>> getMyConversations(String currentUserId) async {
    try {
      final response = await _dioClient.get('/chat');
      final List data = response.data['data'];
      return data.map((e) => ConversationModel.fromJson(e, currentUserId)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // 4. Yeni Sohbet Başlat (GÜNCELLENEN KISIM)
  // String (ID) yerine ConversationModel döndürüyoruz.
  Future<ConversationModel> startConversation(String targetUserId, String currentUserId) async {
    try {
      final response = await _dioClient.post('/chat', data: {
        'targetUserId': targetUserId,
      });

      // Backend'in buradaki yanıtı 'populate' edilmiş olmalı (User bilgileriyle)
      // Eğer populate edilmemişse 'targetUserName' gibi alanlar boş gelebilir.
      return ConversationModel.fromJson(response.data['data'], currentUserId);
    } catch (e) {
      rethrow;
    }
  }
}