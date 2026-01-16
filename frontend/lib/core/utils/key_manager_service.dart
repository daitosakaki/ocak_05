import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cryptography/cryptography.dart';
import 'package:super_app/core/utils/logger.dart';

class KeyManagerService {
  static final KeyManagerService _instance = KeyManagerService._internal();
  factory KeyManagerService() => _instance;
  KeyManagerService._internal();

  final _storage = const FlutterSecureStorage();
  final _algorithm = X25519();

  SimpleKeyPair? _keyPair;
  String? _publicKeyString;

  // --- GETTERS ---
  SimpleKeyPair? get keyPair => _keyPair; // <-- EncryptionService için gerekli
  String get publicKey => _publicKeyString ?? '';
  bool get hasKey => _keyPair != null;

  // --- INIT ---
  Future<void> init() async {
    final storedPrivateKey = await _storage.read(key: 'private_key');
    final storedPublicKey = await _storage.read(key: 'public_key');

    if (storedPrivateKey != null && storedPublicKey != null) {
      await _loadKeysFromBytes(
        base64Decode(storedPrivateKey),
        base64Decode(storedPublicKey),
      );
    } else {
      Logger.d("Yeni anahtar oluşturuluyor...");
      await _generateAndSaveKeys();
    }
  }

  // --- EXPORT (DIŞA AKTAR) ---
  Future<String?> exportPrivateKey() async {
    if (_keyPair == null) return null;
    // Özel anahtarı (seed) byte olarak al ve Base64'e çevir
    final privateBytes = await _keyPair!.extractPrivateKeyBytes();
    return base64Encode(privateBytes);
  }

  // --- IMPORT (İÇE AKTAR) ---
  Future<void> importPrivateKey(String base64PrivateKey) async {
    try {
      final privateKeyBytes = base64Decode(base64PrivateKey);

      // Seed'den yeni KeyPair türet
      final newKeyPair = await _algorithm.newKeyPairFromSeed(privateKeyBytes);
      final newPublicKeyObj = await newKeyPair.extractPublicKey();

      // 1. Önce Hafızaya ve Diske Kaydet
      await _saveKeys(privateKeyBytes, newPublicKeyObj.bytes);

      // 2. RAM'deki değerleri güncelle
      await _loadKeysFromBytes(privateKeyBytes, newPublicKeyObj.bytes);

      Logger.d("✅ Anahtar başarıyla içe aktarıldı!");
    } catch (e) {
      Logger.e("Import hatası: $e");
      throw Exception("Geçersiz Anahtar Formatı");
    }
  }

  // --- YARDIMCI METODLAR ---
  Future<void> _loadKeysFromBytes(List<int> private, List<int> public) async {
    _keyPair = SimpleKeyPairData(
      private,
      publicKey: SimplePublicKey(public, type: KeyPairType.x25519),
      type: KeyPairType.x25519,
    );
    _publicKeyString = base64Encode(public);
  }

  Future<void> _generateAndSaveKeys() async {
    final keyPair = await _algorithm.newKeyPair();
    final privateBytes = await keyPair.extractPrivateKeyBytes();
    final publicObj = await keyPair.extractPublicKey();

    await _saveKeys(privateBytes, publicObj.bytes);
    await _loadKeysFromBytes(privateBytes, publicObj.bytes);
  }

  Future<void> _saveKeys(List<int> privateBytes, List<int> publicBytes) async {
    final privateString = base64Encode(privateBytes);
    final publicString = base64Encode(publicBytes);

    await _storage.write(key: 'private_key', value: privateString);
    await _storage.write(key: 'public_key', value: publicString);
  }
}