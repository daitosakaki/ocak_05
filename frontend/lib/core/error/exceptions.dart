// lib/core/error/exceptions.dart

import 'package:dio/dio.dart';

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic cause;

  ServerException({required this.message, this.statusCode, this.cause});

  // Backend'den gelen JSON yanıtını işler
  factory ServerException.fromDioException(DioException error) {
    String errorMessage = 'Bilinmeyen bir hata oluştu';
    int? statusCode = error.response?.statusCode;

    try {
      // Backend: res.status(400).json({ success: false, message: "Hata mesajı" })
      if (error.response?.data != null && error.response?.data is Map) {
        final data = error.response!.data;

        // Backend'deki 'message' alanını okuyoruz
        if (data['message'] != null) {
          errorMessage = data['message'];
        }
        // Bazen backend validation hatalarını 'errors' dizisi olarak dönebilir
        else if (data['errors'] != null) {
          errorMessage = data['errors'].toString();
        }
      }
    } catch (e) {
      // JSON parse hatası olursa varsayılan mesaj kalır
    }

    return ServerException(
      message: errorMessage,
      statusCode: statusCode,
      cause: error,
    );
  }

  @override
  String toString() {
    return 'ServerException: $message (Status Code: $statusCode)';
  }
}

class CacheException implements Exception {
  final String message;
  final dynamic cause;

  CacheException({required this.message, this.cause});

  @override
  String toString() {
    return 'CacheException: $message (Cause: $cause)';
  }
}

class AuthException implements Exception {
  final String message;
  final dynamic cause;

  AuthException({required this.message, this.cause});

  @override
  String toString() {
    return 'AuthException: $message (Cause: $cause)';
  }
}