import '../../../user/domain/entities/user_entity.dart';

abstract class AuthRepository {
  /// E-posta ve şifre ile giriş yapar.
  /// Başarılı olursa tokenları kaydeder ve UserEntity döner.
  Future<UserEntity> login({required String email, required String password});

  /// Google ile giriş yapar.
  /// Başarılı olursa tokenları kaydeder ve UserEntity döner.
  Future<UserEntity> loginWithGoogle();

  /// Apple ile giriş yapar.
  /// Başarılı olursa tokenları kaydeder ve UserEntity döner.
  Future<UserEntity> loginWithApple();

  /// Uygulama açılışında token kontrolü yapar.
  /// Token varsa sunucudan 'Me' (Profilim) bilgisini çeker.
  Future<UserEntity?> checkAuthStatus();

  /// Çıkış yapar (Tokenları siler).
  Future<void> logout();
}