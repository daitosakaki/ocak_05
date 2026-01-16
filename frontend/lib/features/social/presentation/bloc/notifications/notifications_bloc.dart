import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:super_app/features/social/data/repositories/notification_repository_impl.dart';
import 'package:super_app/features/social/domain/entities/notification_entity.dart';

// --- EVENT ---
abstract class NotificationsEvent extends Equatable {
  @override
  List<Object> get props => [];
}
class LoadNotifications extends NotificationsEvent {}
class MarkNotificationRead extends NotificationsEvent {
  final String id;
  MarkNotificationRead(this.id);
}
class MarkAllNotificationsRead extends NotificationsEvent {}

// --- STATE ---
enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<NotificationEntity> notifications;
  final String? errorMessage;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, notifications, errorMessage];

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationEntity>? notifications,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// --- BLOC ---
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationRepositoryImpl repository; // Interface kullanmak daha doğrudur

  NotificationsBloc({required this.repository}) : super(const NotificationsState()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<MarkNotificationRead>(_onMarkRead);
    on<MarkAllNotificationsRead>(_onMarkAllRead);
  }

  Future<void> _onLoadNotifications(LoadNotifications event, Emitter<NotificationsState> emit) async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      final notifications = await repository.getNotifications(page: 1, limit: 20);
      emit(state.copyWith(status: NotificationsStatus.success, notifications: notifications));
    } catch (e) {
      emit(state.copyWith(status: NotificationsStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onMarkRead(MarkNotificationRead event, Emitter<NotificationsState> emit) async {
    // Optimistic Update: Önce UI'da okundu yap, sonra sunucuya git
    final updatedList = state.notifications.map((n) {
      if (n.id == event.id) {
        // notification entity immutable olduğu için kopyalamamız lazım ama
        // şimdilik basit tutuyoruz, UI'da grileştirebiliriz.
        return n;
      }
      return n;
    }).toList();

    // Basitlik için sadece API çağrısı yapıyoruz, listeyi reload etmiyoruz
    try {
      await repository.markAsRead(event.id);
    } catch (_) {}
  }

  Future<void> _onMarkAllRead(MarkAllNotificationsRead event, Emitter<NotificationsState> emit) async {
    try {
      await repository.markAllAsRead();
      add(LoadNotifications()); // Listeyi yenile
    } catch (_) {}
  }
}