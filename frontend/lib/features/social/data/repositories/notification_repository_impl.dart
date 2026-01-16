import 'package:super_app/core/error/exceptions.dart';
import 'package:super_app/features/social/data/datasources/notification_remote_datasource.dart';
import 'package:super_app/features/social/domain/entities/notification_entity.dart';

// Abstract sınıfı da domain klasörüne eklemelisin:
// abstract class NotificationRepository { ... } (DataSource ile aynı metodlar)

class NotificationRepositoryImpl { // implements NotificationRepository eklemeyi unutma
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({required this.remoteDataSource});

  Future<List<NotificationEntity>> getNotifications({required int page, required int limit}) async {
    try {
      return await remoteDataSource.getNotifications(page: page, limit: limit);
    } catch (e) {
      throw ServerException(message: "Bildirimler alınamadı");
    }
  }

  Future<void> markAsRead(String id) async {
    await remoteDataSource.markAsRead(id);
  }

  Future<void> markAllAsRead() async {
    await remoteDataSource.markAllAsRead();
  }
}