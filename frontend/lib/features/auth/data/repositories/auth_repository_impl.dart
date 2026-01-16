import 'package:dio/dio.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/utils/logger.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalStorageService localStorageService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorageService,
  });

  Future<void> _saveTokensIfPresent(UserEntity user) async {
    if (user.accessToken != null && user.accessToken!.isNotEmpty) {
      await localStorageService.setAccessToken(user.accessToken!);
      Logger.d(() => "✅ Repository: Access Token kaydedildi.");
    }
    if (user.refreshToken != null && user.refreshToken!.isNotEmpty) {
      await localStorageService.setRefreshToken(user.refreshToken!);
    }
  }

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    Logger.d(() => "✅ AuthRepositoryImpl: login");

    try {
      // 1. Data Source'dan LoginResponseModel (User + Token) al
      final loginResponse = await remoteDataSource.login(email, password);

      // 2. Token'ı Local Storage'a kaydet
      // Access Token zorunludur. Refresh Token opsiyonel olabilir.
      if (loginResponse.accessToken.isNotEmpty) {
        await localStorageService.setAccessToken(loginResponse.accessToken);
      }

      if (loginResponse.refreshToken != null && loginResponse.refreshToken!.isNotEmpty) {
        // Eğer LocalStorageService içinde setRefreshToken varsa:
        // await localStorageService.setRefreshToken(loginResponse.refreshToken!);
      }

      // 3. Domain katmanına sadece UserEntity döndür
      return loginResponse.user;

    } on DioException catch (e) {
      // API'den dönen hata mesajını yakala
      throw ServerException(
        message: e.response?.data['message'] ?? t.strings.auth.errors.wrong_password,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      // Beklenmeyen hatalar
      throw ServerException(message: t.strings.general.error);
    }
  }

  @override
  Future<UserEntity?> checkAuthStatus() async {
    try {
      Logger.d(() => "✅ AuthRepositoryImpl: checkAuthStatus");

      // 1. Cihazda kayıtlı Token var mı?
      final token = await localStorageService.getAccessToken();

      // Token yoksa kullanıcı giriş yapmamış demektir.
      if (token == null || token.isEmpty) return null;

      // 2. Token varsa, sunucudan güncel kullanıcı bilgisini ("Me") çek
      // AuthInterceptor, isteğe token'ı otomatik ekleyecektir.
      final user = await remoteDataSource.getMe();
      return user;

    } catch (e) {
      // Token geçersizse (401) veya başka bir sorun varsa oturumu temizle.
      // Bu sayede kullanıcı sonsuz döngüde kalmaz, login ekranına atılır.
      await localStorageService.clearAll();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    Logger.d(() => "✅ AuthRepositoryImpl: logout");

    try {
      // Sunucu tarafında oturumu sonlandırmayı dene (Opsiyonel)
      await remoteDataSource.logout();
    } catch (_) {
      // Sunucu hatası olsa bile (örn. internet yok), client tarafında çıkış yapılmalı.
      // Hatayı yutuyoruz.
    } finally {
      // Kesinlikle tokenları sil
      await localStorageService.clearAll();
    }
  }

  @override
  Future<UserEntity> loginWithGoogle() async {
    Logger.d(() => "✅ AuthRepositoryImpl: loginWithGoogle");
    try {
      final loginResponse = await remoteDataSource.loginWithGoogle();
      await _saveTokensIfPresent(loginResponse);
      return loginResponse;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? t.strings.auth.errors.social_login_failed,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: t.strings.general.error);
    }
  }

  @override
  Future<UserEntity> loginWithApple() async {
    Logger.d(() => "✅ AuthRepositoryImpl: loginWithApple");
    try {
      final loginResponse = await remoteDataSource.loginWithApple();
      await _saveTokensIfPresent(loginResponse);

      return loginResponse;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? t.strings.auth.errors.social_login_failed,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: t.strings.general.error);
    }
  }
}