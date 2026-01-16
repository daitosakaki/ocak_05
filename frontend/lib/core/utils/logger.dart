import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class Logger {
  // Renk kodları (Sadece IDE terminalinde çalışır, iOS/Android native loglarında görünmeyebilir)
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';

  static void _log(LogLevel level, dynamic message) {
    // KRİTİK KONTROL: Uygulama Release modda çalışıyorsa bu blok ASLA çalışmaz.
    if (kDebugMode) {
      final now = DateTime.now();
      String color;
      String levelStr;

      switch (level) {
        case LogLevel.debug:
          color = _blue;
          levelStr = 'DEBUG';
          break;
        case LogLevel.info:
          color = _green;
          levelStr = 'INFO';
          break;
        case LogLevel.warning:
          color = _yellow;
          levelStr = 'WARNING';
          break;
        case LogLevel.error:
          color = _red;
          levelStr = 'ERROR';
          break;
      }

      // Mesaj bir fonksiyon ise (Lazy Loading), burada çalıştırıp string'e çeviriyoruz.
      // Bu sayede, log kapalıyken string birleştirme maliyeti oluşmaz.
      final msgStr = message is Function ? message() : message.toString();

      // 'print' yerine 'debugPrint' kullanıyoruz.
      // debugPrint, Android'de uzun logların kesilmesini engeller.
      debugPrint('$color[$levelStr] ${now.hour}:${now.minute}:${now.second} -> $msgStr$_reset');
    }
  }

  /// Hata ayıklama logları (Geliştirme süreci)
  static void d(dynamic message) {
    _log(LogLevel.debug, message);
  }

  /// Bilgilendirme logları (Akış takibi)
  static void i(dynamic message) {
    _log(LogLevel.info, message);
  }

  /// Uyarı logları (Potansiyel sorunlar)
  static void w(dynamic message) {
    _log(LogLevel.warning, message);
  }

  /// Hata logları (Try-Catch blokları)
  static void e(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    String errorMessage = message.toString();
    if (error != null) {
      errorMessage += '\nError: $error';
    }
    if (stackTrace != null) {
      errorMessage += '\nStackTrace: $stackTrace';
    }
    _log(LogLevel.error, errorMessage);
  }
}