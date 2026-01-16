import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart'; // Yerelleştirme dosyası
import 'package:super_app/features/social/domain/entities/notification_entity.dart';
import 'package:super_app/features/social/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('tr', timeago.TrMessages());
  }

  @override
  Widget build(BuildContext context) {
    // Dil kodunu al (tr, en vb.)
    final currentLocale = TranslationProvider.of(context).locale.languageCode;

    return BlocProvider(
      create: (context) => sl<NotificationsBloc>()..add(LoadNotifications()),
      child: Scaffold(
        appBar: AppBar(
          // strings.g.dart'tan başlık
          title: Text(t.strings.navigation.notifications),
          actions: [
            BlocBuilder<NotificationsBloc, NotificationsState>(
              builder: (context, state) {
                // Eğer liste boşsa butonu gösterme
                if (state.notifications.isEmpty) return const SizedBox.shrink();

                return IconButton(
                  icon: const Icon(Icons.done_all, color: AppColors.primary),
                  // "Hepsini okundu işaretle" çevirisi (yoksa varsayılan metin)
                  tooltip: t.strings.notifications.mark_all_read,
                  onPressed: () {
                    context.read<NotificationsBloc>().add(MarkAllNotificationsRead());
                  },
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<NotificationsBloc, NotificationsState>(
          builder: (context, state) {
            // 1. Yükleniyor Durumu
            if (state.status == NotificationsStatus.loading) {
              return AppIndicator();
            }

            // 2. Hata Durumu
            if (state.status == NotificationsStatus.failure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(AppIcons.errorOutline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(state.errorMessage ?? t.strings.general.error),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () => context.read<NotificationsBloc>().add(LoadNotifications()), child: Text(t.strings.general.retry)),
                  ],
                ),
              );
            }

            // 3. Boş Liste Durumu
            if (state.notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.notificationOff, size: 80, color:  AppColors.subtitleGrey),
                    const SizedBox(height: 16),
                    Text(t.strings.notifications.empty, style: TextStyle(color: AppColors.subtitleGrey, fontSize: 16)),
                  ],
                ),
              );
            }

            // 4. Dolu Liste Durumu
            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationsBloc>().add(LoadNotifications());
              },
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: state.notifications.length,
                separatorBuilder: (context, index) => const Divider(height: 1, indent: 70),
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  return _NotificationItem(notification: notification, locale: currentLocale);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final NotificationEntity notification;
  final String locale;

  const _NotificationItem({required this.notification, required this.locale});

  @override
  Widget build(BuildContext context) {
    final backgroundColor = notification.isRead ? null : AppColors.primary.withValues(alpha: 0.08);

    return Material(
      color: backgroundColor,
      child: InkWell(
        onTap: () => _handleTap(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Avatar (Sol)
              GestureDetector(
                onTap: () {
                  context.push(AppRoutes.userProfilePath(notification.fromUser.id));
                },
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: notification.fromUser.profileImage != null ? NetworkImage(notification.fromUser.profileImage!) : null,
                      child: notification.fromUser.profileImage == null
                          ? Text(
                              notification.fromUser.username.isNotEmpty ? notification.fromUser.username[0].toUpperCase() : "?",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    Positioned(bottom: 0, right: 0, child: _buildBadgeIcon()),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // 2. Metin ve Tarih (Orta)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style.copyWith(fontSize: 14),
                        children: [
                          TextSpan(
                            text: "${notification.fromUser.username} ",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: _getLocalizedMessage()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Zaman (5 dk önce vb.)
                    Text(
                      timeago.format(notification.createdAt, locale: locale),
                      style: TextStyle(color:  AppColors.subtitleGrey, fontSize: 12),
                    ),
                  ],
                ),
              ),

              // 3. Post Önizleme veya Takip Butonu (Sağ)
              if (notification.type == NotificationType.follow)
                _buildFollowButton(context)
              else if (notification.postId != null)
                const Icon(AppIcons.forward, size: 14, color: AppColors.subtitleGrey),
            ],
          ),
        ),
      ),
    );
  }

  // Bildirim tipine göre küçük rozet ikonu
  Widget _buildBadgeIcon() {
    IconData icon;
    Color color;

    switch (notification.type) {
      case NotificationType.like:
        icon = AppIcons.likeOutline;
        color = Colors.red;
        break;
      case NotificationType.comment:
        icon = AppIcons.replyOutline;
        color = Colors.blue;
        break;
      case NotificationType.follow:
        icon = AppIcons.likeOutline;
        color = Colors.purple;
        break;
      default:
        icon = AppIcons.notifications;
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.all(1),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, size: 12, color: Colors.white),
      ),
    );
  }

  // Yerelleştirilmiş Mesaj Metni
  String _getLocalizedMessage() {
    switch (notification.type) {
      case NotificationType.like:
        return t.strings.notifications.types.like; // "gönderini beğendi."
      case NotificationType.comment:
        return "${t.strings.notifications.types.comment} ${notification.message ?? ''}";
      case NotificationType.follow:
        return t.strings.notifications.types.follow; // "seni takip etti."
      default:
        return notification.message ?? "";
    }
  }

  // Takip Bildirimi için Basit Buton (Görsel)
  Widget _buildFollowButton(BuildContext context) {
    // Not: Burada 'Geri Takip Et' fonksiyonu bağlanabilir.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
      child: const Text(
        "Profil", // Veya "Geri Takip Et"
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _handleTap(BuildContext context) {
    // Okunmadıysa okundu işaretle
    if (!notification.isRead) {
      context.read<NotificationsBloc>().add(MarkNotificationRead(notification.id));
    }

    // Yönlendirme
    if (notification.type == NotificationType.follow) {
      context.push(AppRoutes.userProfilePath(notification.fromUser.id));
    } else if (notification.postId != null) {
      context.push(AppRoutes.postDetailPath(notification.postId!));
    }
  }
}
