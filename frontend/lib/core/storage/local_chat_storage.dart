import 'dart:async';
import 'package:path/path.dart' show join;
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:super_app/core/utils/logger.dart';
import '../../features/chat/data/models/message_model.dart';

class LocalChatStorage {
  static final LocalChatStorage _instance = LocalChatStorage._internal();
  static Database? _database;
  static String? _currentUserId;

  factory LocalChatStorage() => _instance;

  LocalChatStorage._internal();

  // 1. BAŞLATMA (DIŞARIDAN ÇAĞRILIR)
  Future<void> init(String secretKey, String userId) async {
    if (_database != null && _currentUserId == userId) return;

    if (_database != null && _currentUserId != userId) {
      await _database!.close();
      _database = null;
    }

    _currentUserId = userId;
    await _initDatabase(secretKey, userId);
    Logger.d("⚠️LocalChatStorage init");

  }

  // 2. VERİTABANI OLUŞTURMA (ÖZEL METOD)
  Future<Database> _initDatabase(String secretKey, String userId) async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final fileName = 'chat_user_$userId.db';
    final path = join(dbPath, fileName);

    _database = await openDatabase(
      path,
      password: secretKey, // <-- Artık hata vermez
      version: 1,
      onCreate: (db, version) async {
        Logger.d("✨ Veritabanı ilk kez oluşturuluyor!");
        await db.execute('''
          CREATE TABLE messages(
            id TEXT PRIMARY KEY,
            conversationId TEXT,
            senderId TEXT,
            content TEXT,
            type TEXT,
            createdAt TEXT,
            senderPublicKey TEXT
          )
        ''');
        await db.execute('CREATE INDEX idx_conversation_id ON messages(conversationId)');
      },
    );

    Logger.d("⚠️ LocalChatStorage _initDatabase");
    return _database!;
  }

  // 3. KAPATMA
  Future<void> close() async {
    await _database?.close();
    _database = null;
    _currentUserId = null;
    Logger.d("⚠️LocalChatStorage close");

  }

  // ===========================================================================
  // CRUD İŞLEMLERİ (DÜZELTİLMİŞ KISIMLAR)
  // _initDatabase() çağrısı YERİNE _database kontrolü yapıyoruz.
  // ===========================================================================

  Future<List<MessageModel>> getMessages(String conversationId, String currentUserId) async {
    if (_database == null) return [];

    final maps = await _database!.query(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
      orderBy: 'createdAt DESC',
    );
    Logger.d("⚠️LocalChatStorage getMessages");

    return List.generate(maps.length, (i) {
      return MessageModel.fromSql(maps[i], currentUserId);
    });
  }

  Future<void> saveMessages(List<MessageModel> messages) async {
    if (_database == null) return; // <-- DÜZELTME

    final batch = _database!.batch();
    for (var msg in messages) {
      batch.insert(
        'messages',
        msg.toSqlMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
    Logger.d("⚠️LocalChatStorage saveMessages");

  }

  Future<void> addMessage(MessageModel message) async {
    if (_database == null) return; // <-- DÜZELTME

    await _database!.insert(
      'messages',
      message.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    Logger.d("⚠️LocalChatStorage addMessage");

  }

  Future<void> deleteMessage(String messageId) async {
    if (_database == null) return; // <-- DÜZELTME

    await _database!.delete(
      'messages',
      where: 'id = ?',
      whereArgs: [messageId],
    );
    Logger.d("⚠️LocalChatStorage deleteMessage");

  }

  Future<void> clearConversation(String conversationId) async {
    if (_database == null) return; // <-- DÜZELTME

    await _database!.delete(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
    );
    Logger.d("⚠️LocalChatStorage clearConversation");

  }
}