class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String type;
  final DateTime createdAt;
  final bool isMe;
  final String senderPublicKey;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isMe = false,
    this.senderPublicKey = '',
  });

  factory MessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    // 1. Sender Public Key Çıkarma (Güvenli)
    String pk = '';
    if (json['senderId'] is Map && json['senderId']['publicKey'] != null) {
      pk = json['senderId']['publicKey'] ?? '';
    }

    // 2. Sender ID Çıkarma (Güvenli)
    String sId = '';
    if (json['senderId'] is Map) {
      sId = json['senderId']['_id'] ?? '';
    } else if (json['senderId'] is String) {
      sId = json['senderId'];
    }

    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      senderId: sId, // <-- Null Check yapılmış değişken
      content: json['content'] ?? '', // <-- Null Check
      type: json['type'] ?? 'text',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isMe: sId == currentUserId,
      senderPublicKey: pk,
    );


  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'senderPublicKey': senderPublicKey,
    };
  }

  factory MessageModel.fromSql(Map<String, dynamic> map, String currentUserId) {
    final sId = map['senderId'] ?? '';
    return MessageModel(
      id: map['id'],
      conversationId: map['conversationId'],
      senderId: sId,
      content: map['content'],
      type: map['type'],
      createdAt: DateTime.parse(map['createdAt']),
      isMe: sId == currentUserId,
      senderPublicKey: map['senderPublicKey'] ?? '',
    );
  }

  Map<String, dynamic> toSqlMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'senderPublicKey': senderPublicKey,
    };
  }

  // ... (fromFcmData ve copyWith aynı kalabilir)
  factory MessageModel.fromFcmData(Map<String, dynamic> data, String currentUserId) {
    return MessageModel(
      id: data['messageId'] ?? '',
      conversationId: data['conversationId'] ?? '',
      senderId: data['senderId'] ?? '',
      content: data['encryptedContent'] ?? '',
      type: data['type'] ?? 'text',
      createdAt: DateTime.tryParse(data['sentAt'] ?? '') ?? DateTime.now(),
      isMe: data['senderId'] == currentUserId,
      senderPublicKey: data['senderPublicKey'] ?? '',
    );
  }

  MessageModel copyWith({
    String? content,
    String? senderPublicKey,
    String? id,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId,
      senderId: senderId,
      content: content ?? this.content,
      type: type,
      createdAt: createdAt,
      isMe: isMe,
      senderPublicKey: senderPublicKey ?? this.senderPublicKey,
    );
  }
}