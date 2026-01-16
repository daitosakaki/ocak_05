import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/auth/domain/usecases/login_usecase.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/validators.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase _loginUseCase;

  LoginBloc({required LoginUseCase loginUseCase})
      : _loginUseCase = loginUseCase,
        super(const LoginState()) {

    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginPasswordVisibilityChanged>(_onVisibilityChanged);
    on<LoginSubmitted>(_onSubmitted);
  }

  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      email: event.email,
      status: LoginStatus.initial, // Hata varsa temizle
      errorMessage: null,
    ));
  }

  void _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      password: event.password,
      status: LoginStatus.initial,
      errorMessage: null,
    ));
  }

  void _onVisibilityChanged(
      LoginPasswordVisibilityChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> _onSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {

    // 1. Validasyon Kontrolü (Validators sınıfını kullanıyoruz)
    final emailError = Validators.email(state.email);
    final passwordError = Validators.password(state.password);

    if (emailError != null || passwordError != null) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: emailError ?? passwordError,
      ));
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));

    try {
      // 2. UseCase Çağrısı
      await _loginUseCase.call(LoginParams(
        email: state.email,
        password: state.password,
      ));

      // 3. Başarılı
      emit(state.copyWith(status: LoginStatus.success));

    } on ServerException catch (e) {
      // Repository'den gelen özel hata (örn: Yanlış şifre)
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      // Beklenmeyen hata
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: t.strings.general.error,
      ));
    }
  }
}

/*

💡 UI Entegrasyon İpucu
LoginPage içinde bu iki Bloc'u şu şekilde birbirine bağlayabilirsiniz:

Dart

// Login Butonu Listener'ı
BlocListener<LoginBloc, LoginState>(
  listener: (context, state) {
    if (state.status == LoginStatus.success) {
      // 1. AuthBloc'a haber ver (Oturum açıldı, User'ı yenile)
      context.read<AuthBloc>().add(AuthUserChanged());

      // 2. Ana sayfaya yönlendir (GoRouter AuthBloc'u dinliyorsa buna gerek kalmayabilir)
      // context.go('/home');
    } else if (state.status == LoginStatus.failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Hata')),
      );
    }
  },
  child: ...
)

*/