import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:super_app/config/app_config.dart';
import 'package:super_app/core/constants/api_constants.dart';
import 'package:super_app/core/error/exceptions.dart';
import '../utils/logger.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class DioClient {
  late final Dio _dio;

  final AuthInterceptor _authInterceptor;
  final LoggingInterceptor _loggingInterceptor;

  DioClient({required AuthInterceptor authInterceptor, required LoggingInterceptor loggingInterceptor})
      : _authInterceptor = authInterceptor,
        _loggingInterceptor = loggingInterceptor {
    _dio = Dio();

    _dio
      ..options.baseUrl = ApiConstants.baseUrl
      ..options.connectTimeout = const Duration(seconds: 15)
      ..options.receiveTimeout = const Duration(seconds: 15)
      ..options.responseType = ResponseType.json
      ..interceptors.addAll([
        _loggingInterceptor,
        _authInterceptor,
        if (kDebugMode)
          InterceptorsWrapper(
            onResponse: (response, handler) async {
              await Future.delayed(const Duration(seconds: AppConfig.apiDelaySeconds));
              handler.next(response);
            },
          ),
      ]);
  }

  // Dışarıya saf Dio instance'ını veriyoruz
  Dio get instance => _dio;

  // --- Yardımcı Metodlar ---

  Future<Response> get(String url, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(url, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ServerException.fromDioException(e);
    }
  }

  Future<Response> post(String url, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(url, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      Logger.e(e.toString());

      throw ServerException.fromDioException(e);
    }
  }

  Future<Response> put(String url, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.put(url, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ServerException.fromDioException(e);
    }
  }

  Future<Response> delete(String url, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.delete(url, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ServerException.fromDioException(e);
    }
  }
}
