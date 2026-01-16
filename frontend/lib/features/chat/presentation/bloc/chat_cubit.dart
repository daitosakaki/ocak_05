import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:super_app/core/utils/encryption_service.dart';
import 'package:super_app/core/storage/local_chat_storage.dart';
import 'package:super_app/core/utils/logger.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/message_model.dart';

// --- STATE ---
abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageModel> messages;
  final bool isSending;
  ChatLoaded(this.messages, {this.isSending = false});}

class ChatError extends ChatState {
  final String message;

  ChatError(this.message);
}

// --- CUBIT ---
class ChatCubit extends Cubit<ChatState> {
  final ChatRemoteDataSource _repository;
  final LocalChatStorage _localStorage;

  final String _currentUserId;
  final String _conversationId;
  final String _targetUserId;
  final String _targetUserPublicKey;

  StreamSubscription? _fcmSubscription;
  List<MessageModel> _messages = [];

  ChatCubit({
    required ChatRemoteDataSource repository,
    required LocalChatStorage localStorage,
    required String currentUserId,
    required String conversationId,
    required String targetUserId,
    required String targetUserPublicKey,
  }) : _repository = repository,
       _localStorage = localStorage,
       _currentUserId = currentUserId,
       _conversationId = conversationId,
       _targetUserId = targetUserId,
       _targetUserPublicKey = targetUserPublicKey,
       super(ChatInitial()) {
    _init();
  }

  void _init() {
    loadMessages();
    _listenToFcm();
  }

  Future<void> loadMessages() async {
    emit(ChatLoading());

    // 1. Önce YEREL veritabanından (SQFLITE) oku
    try {
      final localMsgs = await _localStorage.getMessages(
        _conversationId,
        _currentUserId,
      );
      if (localMsgs.isNotEmpty) {
        _messages = localMsgs;
        emit(ChatLoaded(List.from(_messages)));
      }
    } catch (e) {
      Logger.d("Yerel veri okuma hatası: $e");
    }

    // 2. Sunucudan veriyi çek ve güncelle
    try {
      final rawMessages = await _repository.getMessages(
        _conversationId,
        _currentUserId,
      );

      final decryptedMessages = await Future.wait(
        rawMessages.map((msg) async {
          String keyToUse = msg.isMe
              ? _targetUserPublicKey
              : msg.senderPublicKey;
          if (keyToUse.isEmpty) return msg;

          final decryptedContent = await EncryptionService.decryptMessage(
            msg.content,
            keyToUse,
          );
          return msg.copyWith(content: decryptedContent);
        }),
      );

      _messages = decryptedMessages;

      // Verileri yerele yedekle (Batch Insert)
      await _localStorage.saveMessages(_messages);

      emit(ChatLoaded(List.from(_messages)));
    } catch (e) {
      if (_messages.isEmpty) {
        emit(ChatError("Mesajlar yüklenemedi: $e"));
      }
    }
  }

  Future<void> sendMessage(String text) async {

    if (text.trim().isEmpty) return;
    emit(ChatLoaded(List.from(_messages), isSending: true));
    try {
      final encryptedContent = await EncryptionService.encryptMessage(
        text,
        _targetUserPublicKey,
      );

      if (encryptedContent.isEmpty) {
        emit(ChatError("Şifreleme hatası oluştu"));
        return;
      }

      final sentMessage = await _repository.sendMessage(
        conversationId: _conversationId,
        text: encryptedContent,
        type: 'text',
        currentUserId: _currentUserId,
        targetUserId: _targetUserId,
      );

      final displayMessage = sentMessage.copyWith(content: text);

      _messages.insert(0, displayMessage);

      // Tekil mesajı yerele kaydet
      await _localStorage.addMessage(displayMessage);

      emit(ChatLoaded(List.from(_messages), isSending: false));
    } catch (e) {
      emit(ChatError("Mesaj gönderilemedi: $e"));
      // Hata mesajından sonra eski listeyi geri yükle
      emit(ChatLoaded(List.from(_messages), isSending: false));
    }
  }

  void _listenToFcm() {
    _fcmSubscription = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) async {
      if (message.data['type'] == 'NEW_MESSAGE' &&
          message.data['conversationId'] == _conversationId) {
        String senderKey = message.data['senderPublicKey'] ?? '';
        if (senderKey.isEmpty) senderKey = _targetUserPublicKey;

        final encryptedContent = message.data['encryptedContent'] ?? '';
        final decryptedContent = await EncryptionService.decryptMessage(
          encryptedContent,
          senderKey,
        );

        final newMessage = MessageModel(
          id:
              message.data['messageId'] ??
              'temp_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: message.data['conversationId'],
          senderId: message.data['senderId'],
          content: decryptedContent,
          type: message.data['type'] ?? 'text',
          createdAt:
              DateTime.tryParse(message.data['sentAt'] ?? '') ?? DateTime.now(),
          isMe: false,
          senderPublicKey: senderKey,
        );

        _messages.insert(0, newMessage);

        // Gelen mesajı da yerele ekle
        await _localStorage.addMessage(newMessage);

        if (!isClosed) emit(ChatLoaded(List.from(_messages)));
      }
    });
  }

  // Yerel veritabanından mesaj silme (Context Menu için)
  Future<void> deleteMessageLocally(String messageId) async {
    _messages.removeWhere((msg) => msg.id == messageId);
    await _localStorage.deleteMessage(messageId);
    emit(ChatLoaded(List.from(_messages)));
  }

  @override
  Future<void> close() {
    _fcmSubscription?.cancel();
    return super.close();
  }
}
