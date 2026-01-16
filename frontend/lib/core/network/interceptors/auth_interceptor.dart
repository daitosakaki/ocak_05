import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:super_app/core/constants/api_constants.dart';
import 'package:super_app/core/storage/local_storage_service.dart';
import 'package:super_app/core/utils/logger.dart';

class AuthInterceptor extends Interceptor {
  final LocalStorageService _storageService;
  final VoidCallback onSessionExpired;

  // Concurrency kontrolü
  bool _isRefreshing = false;
  Completer<void>? _refreshTokenCompleter;

  // OPTİMİZASYON: Tek bir Dio instance'ı (Token yenileme ve Retry işlemleri için)
  // Bu instance'a kendi AuthInterceptor'ımızı EKLEMİYORUZ (sonsuz döngü olmaması için).
  late final Dio _internalDio;

  AuthInterceptor({
    required LocalStorageService storageService,
    required this.onSessionExpired,
  }) : _storageService = storageService {
    // _internalDio'yu sadece bir kere başlatıyoruz
    _internalDio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // İsteğe bağlı: İç istekleri de loglamak istersen LoggingInterceptor ekleyebilirsin
    // ama AuthInterceptor eklememeye dikkat et.
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_isPublicEndpoint(options.path)) {
      return handler.next(options);
    }

    final accessToken = await _storageService.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestPath = err.requestOptions.path;

      // Döngü Korumaları
      if (requestPath.contains('/auth/logout') ||
          requestPath.contains('/auth/login') ||
          requestPath.contains('/auth/refresh-token')) {

        if (requestPath.contains('/auth/refresh-token')) {
          await _performLogout();
        }
        return handler.next(err);
      }

      try {
        if (_isRefreshing) {
          if (_refreshTokenCompleter != null) {
            await _refreshTokenCompleter!.future;
          }
          return _retryRequest(err.requestOptions, handler);
        }

        _isRefreshing = true;
        _refreshTokenCompleter = Completer<void>();

        final newAccessToken = await _refreshToken();

        if (newAccessToken != null) {
          await _storageService.setAccessToken(newAccessToken);

          _refreshTokenCompleter?.complete();
          _isRefreshing = false;

          return _retryRequest(err.requestOptions, handler);
        } else {
          _isRefreshing = false;
          _refreshTokenCompleter?.completeError("Refresh failed");
          await _performLogout();
          return handler.next(err);
        }
      } catch (e) {
        _isRefreshing = false;
        if (_refreshTokenCompleter != null && !_refreshTokenCompleter!.isCompleted) {
          _refreshTokenCompleter!.completeError(e);
        }
        await _performLogout();
        return handler.next(err);
      }
    }
    return handler.next(err);
  }

  Future<String?> _refreshToken() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      // OPTİMİZASYON: Hazır _internalDio instance'ını kullanıyoruz
      final response = await _internalDio.post(
        '/auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data['accessToken'] ?? response.data['data']?['accessToken'];
      }
    } catch (e) {
      Logger.e("Token yenileme başarısız: $e");
    }
    return null;
  }

  Future<void> _retryRequest(RequestOptions requestOptions, ErrorInterceptorHandler handler) async {
    final newAccessToken = await _storageService.getAccessToken();

    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $newAccessToken',
      },
    );

    try {
      // OPTİMİZASYON: Yine _internalDio instance'ını kullanıyoruz.
      // Not: request metodunu çağırırken path ve diğer parametreleri veriyoruz.
      final response = await _internalDio.request(
        requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options,
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _performLogout() async {
    await _storageService.clearAll();
    onSessionExpired();
  }

  bool _isPublicEndpoint(String path) {
    return path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/google') ||
        path.contains('/auth/apple');
  }
}