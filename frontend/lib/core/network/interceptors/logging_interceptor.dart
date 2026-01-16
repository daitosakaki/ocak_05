import 'dart:developer'; // Konsola renkli ve düzenli çıktı için
import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log('-------------------------------------------------------------------');
    log('🌍 REQUEST [${options.method}] => PATH: ${options.path}');
    log('📄 CONTENT TYPE: ${options.contentType}');
    log('🔑 HEADERS: ${options.headers}');
    if (options.data != null) {
      log('📦 DATA: ${options.data}');
    }
    log('-------------------------------------------------------------------');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log('-------------------------------------------------------------------');
    log('✅ RESPONSE [${response.statusCode}] => PATH: ${response.requestOptions.path}');
    log('📦 DATA: ${response.data}');
    log('-------------------------------------------------------------------');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log('-------------------------------------------------------------------');
    log('❌ ERROR [${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    log('⚠️ MESSAGE: ${err.message}');
    if (err.response?.data != null) {
      log('📦 ERROR DATA: ${err.response?.data}');
    }
    log('-------------------------------------------------------------------');
    super.onError(err, handler);
  }
}