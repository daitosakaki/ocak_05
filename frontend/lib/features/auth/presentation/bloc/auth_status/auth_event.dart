import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// Uygulama ilk açıldığında tetiklenir (Splash Screen).
class AuthCheckRequested extends AuthEvent {}

class AuthGoogleLoginRequested extends AuthEvent {}

class AuthAppleLoginRequested extends AuthEvent {}

/// Kullanıcı "Çıkış Yap" butonuna bastığında tetiklenir.
class AuthLogoutRequested extends AuthEvent {}

/// Login işlemi başarılı olduğunda AuthBloc'u güncellemek için (Opsiyonel)
/// Genellikle AuthCheckRequested tekrar çağrılarak da yapılabilir.
class AuthUserChanged extends AuthEvent {}
