import 'dart:io';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  // Harici paket (connectivity_plus) listede olmadığı için
  // Saf Dart ile en güvenilir internet kontrol yöntemi:
  // Google DNS'e ping atıp DNS çözümlemesi yapabiliyor muyuz?
  
  @override
  Future<bool> get isConnected async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      return false;
    } on SocketException catch (_) {
      return false;
    }
  }
}