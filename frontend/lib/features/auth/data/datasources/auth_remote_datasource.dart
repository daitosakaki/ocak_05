import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:super_app/core/storage/local_chat_storage.dart';
import 'package:super_app/core/utils/device_utils.dart';
import 'package:super_app/core/utils/key_manager_service.dart';
import 'package:super_app/core/utils/logger.dart';
import 'package:super_app/injection_container.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../user/data/models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Login işleminden dönen veriyi modellemek için yardımcı sınıf.
/// Bu sınıf sadece Data katmanında kullanılır, Domain katmanına çıkmaz.
class LoginResponseModel {
  final UserModel user;
  final String accessToken;
  final String? refreshToken;

  LoginResponseModel({
    required this.user,
    required this.accessToken,
    this.refreshToken,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    // Backend yapısına göre buraları düzenleyebilirsiniz.
    // Örn: { "user": {...}, "tokens": { "access": "..." } }
    // veya { "data": { "user": ..., "token": ... } }

    // Varsayılan Yapı: { "user": {...}, "accessToken": "..." }
    return LoginResponseModel(
      user: UserModel.fromJson(json['user'] ?? json),
      accessToken: json['accessToken'] ?? json['token'] ?? '',
      refreshToken: json['refreshToken'],
    );
  }
}

abstract class AuthRemoteDataSource {
  /// Login olur, User ve Token döner.
  Future<LoginResponseModel> login(String email, String password);

  /// Token ile kullanıcının güncel bilgilerini çeker.
  Future<UserModel> getMe();

  Future<UserModel> loginWithGoogle();

  Future<UserModel> loginWithApple();

  /// Çıkış yapar.
  Future<void> logout();

  /// Şifremi unuttum
  Future<void> forgotPassword(String email);

  /// Kullanıcı adı kontrolü
  Future<bool> checkUsername(String username);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  AuthRemoteDataSourceImpl({required this.firebaseAuth, required this.dio});

  @override
  Future<LoginResponseModel> login(String email, String password) async {
    Logger.d(() => "🚀 AuthRemoteDataSourceImpl login(String email, String password)");
    final deviceInfo = await DeviceUtils.getDetailedDeviceInfo();

    // 1. İsteği At
    final response = await dio.post(
      ApiConstants.authLogin,
      data: {'email': email, 'password': password, 'deviceInfo': deviceInfo},
    );

    // 2. Response Validasyonu (Dio zaten 400+ durumlarda hata fırlatır)
    if (response.data == null) {
      throw ServerException(message: "Sunucudan boş yanıt döndü.");
    }

    // 3. Modeli Oluştur
    // Backend'in dönüş formatına göre response.data['data'] veya direkt response.data olabilir.
    final data = response.data is Map<String, dynamic> ? response.data : {};

    return LoginResponseModel.fromJson(data);
  }

  @override
  Future<UserModel> getMe() async {
    Logger.d(() => "🚀 AuthRemoteDataSourceImpl getMe()");
    // Cihaz Bilgisini Al
    final deviceInfo = await DeviceUtils.getDetailedDeviceInfo();

    // GET isteğinde Body olmadığı için Header'a JSON String olarak ekliyoruz
    final deviceInfoJsonString = jsonEncode(deviceInfo);
    // AuthInterceptor sayesinde Header'a token otomatik eklenir.
    final response = await dio.get(
      ApiConstants.authMe,
      options: Options(headers: {'x-device-info': deviceInfoJsonString}),
    );


    final data = response.data['data'] ?? response.data;

    return UserModel.fromJson(data);
  }

  Future<UserModel> _authenticateWithBackend() async {
    Logger.d(() => "🚀 AuthRemoteDataSourceImpl _authenticateWithBackend()");
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw AuthException(message: "Firebase kullanıcısı bulunamadı.");
      }

      final token = await user.getIdToken(true);
      final publicKey = KeyManagerService().publicKey;
      // Cihaz Bilgisini Al
      final deviceInfo = await DeviceUtils.getDetailedDeviceInfo();


      // --- YENİ EKLENEN KISIM BAŞLANGIÇ ---
      // Backend artık 'req.body.fcmToken' bekliyor, bu yüzden token'ı alıyoruz.
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // Token alınamazsa akış bozulmasın, null gitsin (Backend bunu handle ediyor)
        Logger.d("FCM Token alınamadı: $e");
      }
      // --- YENİ EKLENEN KISIM BİTİŞ ---

      final response = await dio.post(
        ApiConstants.authLogin,
        data: {
          'fcmToken': fcmToken,
          'platform': Platform.isAndroid ? 'android' : 'ios',
          'deviceInfo': deviceInfo,
          'publicKey': publicKey,
        },

        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final responseData = response.data; // { accessToken: "...", data: {...} }

      // 👇 SİHİRLİ DOKUNUŞ: Tokenları User JSON'ına enjekte et
      final userJson = Map<String, dynamic>.from(responseData['data']);
      userJson['accessToken'] = responseData['accessToken'];
      userJson['refreshToken'] = responseData['refreshToken'];


      final secretKey = await KeyManagerService().exportPrivateKey();
      if (secretKey != null) {
        // 2. Kullanıcıya özel veritabanını başlat
        // LocalChatStorage'ı sl'den veya import ile alabilirsiniz
        await sl<LocalChatStorage>().init(secretKey, userJson['_id']);
        Logger.d(
          "✅ AuthBloc: Veritabanı başarıyla açıldı: chat_user_${userJson['_id']}.db",
        );
      } else {
        Logger.d(
          "⚠️ AuthBloc: Anahtar bulunamadı! Veritabanı şifrelenemediği için açılamadı.",
        );
      }

      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      if (e.response != null) {
        throw ServerException(
          message: e.response?.data['message'] ?? "Sunucu hatası",
          cause: e,
        );
      }
      throw ServerException(message: "Bağlantı hatası", cause: e);
    }
  }

  // --- GOOGLE LOGIN ---
  @override
  Future<UserModel> loginWithGoogle() async {
    Logger.d(() => "🚀 AuthRemoteDataSourceImpl loginWithGoogle()");
    try {
      // DÜZELTME 2: Önce initialize etmek ZORUNLUDUR.
      // Bu adım v7+ sürümlerinde atlanırsa hata alırsınız.
      await _googleSignIn.initialize();

      // 1. Google ile tetikle
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      // 2. Auth detaylarını al
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // 4. Firebase'e giriş yap
      await firebaseAuth.signInWithCredential(credential);

      // 5. Backend'e kaydet/giriş yap
      return await _authenticateWithBackend();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: e.message ?? "Google giriş hatası",
        cause: e,
      );
    } on DioException catch (e) {
      String errorMessage = "Sunucuya bağlanılamadı.";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? e.message;
      }
      throw ServerException(message: errorMessage);
    } catch (e) {
      throw AuthException(
        message: "Google girişi sırasında hata: $e",
        cause: e,
      );
    }
  }

  // --- APPLE LOGIN ---
  @override
  Future<UserModel> loginWithApple() async {
    Logger.d(() => "🚀 AuthRemoteDataSourceImpl loginWithApple()");
    try {
      final appleProvider = AppleAuthProvider();
      await FirebaseAuth.instance.signInWithProvider(appleProvider);
      return await _authenticateWithBackend();
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? "Apple giriş hatası", cause: e);
    } catch (e) {
      throw AuthException(
        message: "Apple girişi iptal edildi veya hata oluştu.",
        cause: e,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await dio.post(ApiConstants.authLogout);
    } catch (_) {
      // Logout sırasında hata olsa bile (örn: token süresi dolmuş),
      // client tarafında çıkış işlemi devam etmelidir. Bu yüzden hatayı yutuyoruz.
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    await dio.post(ApiConstants.authForgotPassword, data: {'email': email});
  }

  @override
  Future<bool> checkUsername(String username) async {
    final response = await dio.get(
      ApiConstants.authCheckUsername,
      queryParameters: {'username': username},
    );
    // Backend: { "isAvailable": true }
    return response.data['isAvailable'] ?? false;
  }
}
