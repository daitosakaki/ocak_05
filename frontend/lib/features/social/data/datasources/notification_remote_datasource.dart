import 'package:dio/dio.dart';
import 'package:super_app/features/social/data/models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications({required int page, required int limit});
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final Dio dio;

  NotificationRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<NotificationModel>> getNotifications({required int page, required int limit}) async {
    final response = await dio.get(
      '/notifications',
      queryParameters: {'page': page, 'limit': limit},
    );

    // JSON Parsing Hatasını Önlemek İçin Kontrol (Önceki hatadan ders aldık!)
    final List data = response.data is List ? response.data : response.data['data'] ?? [];

    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await dio.patch('/notifications/$notificationId/read');
  }

  @override
  Future<void> markAllAsRead() async {
    await dio.patch('/notifications/read-all');
  }
}