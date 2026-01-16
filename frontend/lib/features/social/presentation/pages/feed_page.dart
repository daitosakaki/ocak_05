import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'; // ScrollDirection için gerekli
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

import '../../../../injection_container.dart';
import '../bloc/feed/feed_bloc.dart';
import '../bloc/feed/feed_event.dart';
import '../bloc/feed/feed_state.dart';
import '../widgets/post_card.dart';

// Global tanımlı controller (MainWrapper ile iletişim için)
final ScrollController feedScrollController = ScrollController();

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold'ı buradan kaldırdık, BlocProvider sağlayıp View'a devrediyoruz.
    return BlocProvider(create: (context) => sl<FeedBloc>()..add(const FeedLoadEvent()), child: const _FeedView());
  }
}

class _FeedView extends StatefulWidget {
  const _FeedView();

  @override
  State<_FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<_FeedView> {
  // 1. Optimize Yöntem: ValueNotifier
  // UI'ın geri kalanını tetiklemeden sadece dinleyicilere haber verir.
  final ValueNotifier<bool> _isFabVisible = ValueNotifier(true);

  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    // Pagination (Load More) için listener
    feedScrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _isFabVisible.dispose(); // Temizlik
    feedScrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    // Pagination Mantığı
    if (_isBottom && !_isLoadingMore) {
      _isLoadingMore = true;
      context.read<FeedBloc>().add(FeedLoadMoreEvent());

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _isLoadingMore = false);
      });
    }
  }

  bool get _isBottom {
    if (!feedScrollController.hasClients) return false;
    final maxScroll = feedScrollController.position.maxScrollExtent;
    final currentScroll = feedScrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    // 2. Scroll olaylarını dinlemek için NotificationListener
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        // Aşağı kaydırma -> Gizle
        if (notification.direction == ScrollDirection.reverse && _isFabVisible.value) {
          _isFabVisible.value = false;
        }
        // Yukarı kaydırma -> Göster
        else if (notification.direction == ScrollDirection.forward && !_isFabVisible.value) {
          _isFabVisible.value = true;
        }

        // ÖNEMLİ: return false diyerek bildirimin MainWrapper'a da ulaşmasını sağlıyoruz.
        // Böylece BottomNavigationBar da aynı anda gizlenip açılabilir.
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.strings.navigation.home),
          actions: [IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {})],
        ),

        // 3. FAB Animasyonu (Sadece burası rebuild olur)
        floatingActionButton: ValueListenableBuilder<bool>(
          valueListenable: _isFabVisible,
          builder: (context, isVisible, child) {
            return AnimatedScale(scale: isVisible ? 1.0 : 0.0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut, child: child);
          },
          child: FloatingActionButton(
            onPressed: () async {
              // 1. ADIM: Sayfaya git ve kapanmasını bekle (await)
              // Geriye bool döneceğini belirtiyoruz <bool>
              final bool? result = await context.push<bool>('/create-post');

              // 2. ADIM: Eğer dönen değer 'true' ise listeyi yenile
              if (result == true && context.mounted) {
                // Listeyi yenileme event'i gönder
                context.read<FeedBloc>().add(const FeedLoadEvent(isRefresh: true));

                // Opsiyonel (UX): Kullanıcıyı listenin en tepesine kaydır
                if (feedScrollController.hasClients) {
                  feedScrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
                }
              }
            },
            //elevation: 0,
            child: const Icon(AppIcons.quote, size: 30),
          ),
        ),

        body: BlocConsumer<FeedBloc, FeedState>(
          listener: (context, state) {
            if (state.status == FeedStatus.failure && state.posts.isEmpty) {
              ToastService.showError(state.errorMessage ?? t.strings.general.error);
            }
          },
          builder: (context, state) {
            // 1. İLK YÜKLEME
            if (state.status == FeedStatus.loading && state.posts.isEmpty) {
              return AppIndicator();
            }

            // 2. BOŞ LİSTE
            if (state.status == FeedStatus.success && state.posts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.postAdd, size: 80, color: AppColors.subtitleGrey),
                    const SizedBox(height: 16),
                    Text(t.strings.social.feed.empty, style: TextStyle(color: AppColors.subtitleGrey, fontSize: 16)),
                  ],
                ),
              );
            }

            // 3. HATA (Liste boşken)
            if (state.status == FeedStatus.failure && state.posts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(t.strings.general.error),
                    ElevatedButton(onPressed: () => context.read<FeedBloc>().add(const FeedLoadEvent()), child: Text(t.strings.general.retry)),
                  ],
                ),
              );
            }

            // 4. LİSTELEME
            return RefreshIndicator(
              onRefresh: () async {
                final bloc = context.read<FeedBloc>();
                bloc.add(const FeedLoadEvent(isRefresh: true));
                await bloc.stream.firstWhere((state) => state.status != FeedStatus.loading);
              },
              child: ListView.separated(
                controller: feedScrollController,
                itemCount: state.hasReachedMax ? state.posts.length : state.posts.length + 1,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  if (index >= state.posts.length) {
                    return AppIndicator();
                  }
                  return PostCard(key: ValueKey(state.posts[index].id), post: state.posts[index], wherePost: WherePost.feed, );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
