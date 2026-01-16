import 'bootstrap.dart';
import 'super_app.dart';

void main() {
  // Uygulamanın başlatılma mantığını bootstrap dosyasına devrediyoruz.
  // Bu yapı, test edilebilirlik ve hata yakalama (ZoneGuard) için daha güvenlidir.
  bootstrap(() => const SuperApp());
}