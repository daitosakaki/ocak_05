import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:super_app/core/utils/key_manager_service.dart';
import 'package:super_app/core/utils/logger.dart';

class EncryptionService {
  // Şifreleme algoritmaları (Sabit)
  static final _algorithm = X25519();
  static final _aes = AesGcm.with256bits();

  /// 🔒 MESAJ ŞİFRELEME
  static Future<String> encryptMessage(String plainText, String targetPublicKeyBase64) async {
    try {
      if (plainText.isEmpty) return "";

      // 1. Kendi GÜNCEL Private Key'imizi al (Singleton'dan)
      // Yedekten geri yükleme yapıldıysa, bu satır geri yüklenen anahtarı getirir.
      final myKeyPair = KeyManagerService().keyPair;

      if (myKeyPair == null) {
        Logger.d("⚠️ HATA: Şifreleme anahtarı bulunamadı!");
        return "";
      }

      // 2. Karşı tarafın Public Key'ini hazırla
      final targetKeyBytes = base64Decode(targetPublicKeyBase64);
      final targetPublicKey = SimplePublicKey(targetKeyBytes, type: KeyPairType.x25519);

      // 3. Ortak Sırrı (Shared Secret) Hesapla
      final sharedSecret = await _algorithm.sharedSecretKey(
        keyPair: myKeyPair,
        remotePublicKey: targetPublicKey,
      );

      // 4. Mesajı Şifrele (AES-GCM)
      final secretBox = await _aes.encrypt(
        utf8.encode(plainText),
        secretKey: sharedSecret,
      );

      // 5. Şifreli veriyi paketle (Nonce + CipherText + Mac) ve Base64 döndür
      final combined = secretBox.concatenation();
      return base64Encode(combined);

    } catch (e) {
      Logger.d("❌ Şifreleme Hatası: $e");
      return "";
    }
  }

  /// 🔓 ŞİFRE ÇÖZME
  static Future<String> decryptMessage(String encryptedContent, String senderPublicKeyBase64) async {
    try {
      if (encryptedContent.isEmpty) return "";

      // 1. Kendi GÜNCEL Private Key'imizi al
      final myKeyPair = KeyManagerService().keyPair;

      if (myKeyPair == null) {
        // Anahtar henüz yüklenmediyse veya yoksa
        return "Anahtar hatası (Decrypt)";
      }

      // 2. Gönderenin Public Key'ini hazırla
      final senderKeyBytes = base64Decode(senderPublicKeyBase64);
      final senderPublicKey = SimplePublicKey(senderKeyBytes, type: KeyPairType.x25519);

      // 3. Ortak Sırrı (Shared Secret) Hesapla
      // (Şifrelerken kullanılan aynı sırrı türetir)
      final sharedSecret = await _algorithm.sharedSecretKey(
        keyPair: myKeyPair,
        remotePublicKey: senderPublicKey,
      );

      // 4. Şifreli paketi aç
      final combined = base64Decode(encryptedContent);
      final secretBox = SecretBox.fromConcatenation(
        combined,
        nonceLength: 12, // AES-GCM standart nonce uzunluğu
        macLength: 16,   // AES-GCM standart mac uzunluğu
      );

      // 5. Şifreyi Çöz
      final clearTextBytes = await _aes.decrypt(
        secretBox,
        secretKey: sharedSecret,
      );

      return utf8.decode(clearTextBytes);

    } catch (e) {
      // Anahtar uyuşmazlığı veya bozuk veri durumunda burası çalışır.
      // Kullanıcı yedekten yanlış anahtar dönerse veya hiç dönmezse bu hatayı görür.
      return "🔒 Şifreli Mesaj";
    }
  }
}