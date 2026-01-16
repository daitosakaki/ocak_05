import 'package:equatable/equatable.dart';
import '../../../../user/domain/entities/user_entity.dart'; // UserEntity'i User feature'dan alıyoruz

enum AuthStatus { unknown, authenticated, unauthenticated, loading, error }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;

  const AuthState({this.status = AuthStatus.unknown, this.user, this.errorMessage});

  /// Factory constructors for cleaner usage
  factory AuthState.unknown() => const AuthState(status: AuthStatus.unknown);

  factory AuthState.authenticated(UserEntity user) => AuthState(status: AuthStatus.authenticated, user: user);

  factory AuthState.unauthenticated() => const AuthState(status: AuthStatus.unauthenticated);

  factory AuthState.error(String message) => AuthState(status: AuthStatus.error, errorMessage: message);

  @override
  List<Object?> get props => [status, user, errorMessage];
}
