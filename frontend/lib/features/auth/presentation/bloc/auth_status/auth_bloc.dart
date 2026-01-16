import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/usecase/usecase.dart';
import 'package:super_app/core/utils/logger.dart';
import 'package:super_app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/login_with_apple_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/login_with_google_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/logout_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final LoginWithAppleUseCase _loginWithAppleUseCase;
  final LoginWithGoogleUseCase _loginWithGoogleUseCase;
  final LogoutUseCase _logoutUseCase;

  AuthBloc({
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required LoginWithAppleUseCase loginWithAppleUseCase,
    required LoginWithGoogleUseCase loginWithGoogleUseCase,
    required LogoutUseCase logoutUseCase,
  }) : _checkAuthStatusUseCase = checkAuthStatusUseCase,
       _loginWithAppleUseCase = loginWithAppleUseCase,
       _loginWithGoogleUseCase = loginWithGoogleUseCase,
       _logoutUseCase = logoutUseCase,
       super(const AuthState(status: AuthStatus.unknown)) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthUserChanged>(_onAuthUserChanged);
    on<AuthGoogleLoginRequested>(_onGoogleLogin);
    on<AuthAppleLoginRequested>(_onAppleLogin);
  }

  Future<void> _onGoogleLogin(
    AuthGoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      Logger.d("✅✅✅ AuthBloc: _onGoogleLogin");
      final user = await _loginWithGoogleUseCase.call(null);
      emit(AuthState.authenticated(user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> _onAppleLogin(
    AuthAppleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = await _loginWithAppleUseCase.call(null);
      Logger.d("✅✅✅ AuthBloc: ${user.id} _onAppleLogin");
      emit(AuthState.authenticated(user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  /// 🚀 Uygulama Açılışı: Token kontrolü
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // UseCase, geçerli token varsa UserEntity döner, yoksa null/hata döner.
      final user = await _checkAuthStatusUseCase.call(NoParams());

      if (user != null) {

        Logger.d("✅✅✅ AuthBloc: ${user.id} _onAuthCheckRequested");

        emit(AuthState.authenticated(user));
      } else {
        emit(AuthState.unauthenticated());
      }
    } catch (_) {
      // Token geçersiz veya yoksa, kullanıcı giriş yapmamış demektir.
      emit(AuthState.unauthenticated());
    }
  }

  /// 🚪 Çıkış Yapma
  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _logoutUseCase.call(null);
      Logger.d("⚠️ AuthBloc: _onAuthLogoutRequested");
      emit(AuthState.unauthenticated());
    } catch (e) {
      Logger.d("⚠️ AuthBloc: _onAuthLogoutRequested $e");
      // Çıkış yaparken hata olsa bile kullanıcıyı dışarı atmak güvenlidir.
      emit(AuthState.unauthenticated());
    }
  }

  /// 🔄 Kullanıcı Değişimi (Login sonrası tetiklenir)
  Future<void> _onAuthUserChanged(
    AuthUserChanged event,
    Emitter<AuthState> emit,
  ) async {
    Logger.d("⚠️ AuthBloc: _onAuthUserChanged");

    add(AuthCheckRequested());
  }
}
