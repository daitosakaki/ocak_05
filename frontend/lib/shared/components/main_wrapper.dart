import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/presentation/pages/feed_page.dart';

class MainWrapper extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainWrapper({super.key, required this.navigationShell});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  final ValueNotifier<bool> _isNavBarVisible = ValueNotifier(true);

  @override
  void dispose() {
    _isNavBarVisible.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Bu sayıları Bloc'tan veya Provider'dan dinamik almalısın
    final int unreadMessagesCount = 0;
    final int unreadNotificationsCount = 0;

    // Cihazın alt kısmındaki sistem navigasyon çubuğu yüksekliği (Android düğmeleri veya iOS Home bar)
    final double bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    const double navBarHeight = 72.0;

    return Scaffold(
      // Body'deki scroll hareketlerini dinliyoruz
      body: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.direction == ScrollDirection.reverse && _isNavBarVisible.value) {
            _isNavBarVisible.value = false;
          } else if (notification.direction == ScrollDirection.forward && !_isNavBarVisible.value) {
            _isNavBarVisible.value = true;
          }
          return true;
        },
        child: widget.navigationShell,
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: _isNavBarVisible,
        builder: (context, isVisible, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            // Görünürse: (Bar Yüksekliği + Sistem Boşluğu), Gizliyse: 0
            height: isVisible ? (navBarHeight + bottomPadding) : 0,

            // Animasyon sırasında taşma hatası (overflow) olmaması için SingleChildScrollView
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NavigationBarTheme(
                    data: NavigationBarThemeData(
                      indicatorColor: Colors.transparent,
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      iconTheme: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return const IconThemeData(color: AppColors.primary, size: 30);
                        }
                        return const IconThemeData(color: AppColors.textSecondaryLight, size: 24);
                      }),
                    ),
                    child: NavigationBar(
                      height: navBarHeight,
                      elevation: 0,
                      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                      selectedIndex: widget.navigationShell.currentIndex,
                      onDestinationSelected: (index) {
                        if (index == 0 && widget.navigationShell.currentIndex == 0) {
                          if (feedScrollController.hasClients) {
                            feedScrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                          }
                        }
                        widget.navigationShell.goBranch(index, initialLocation: index == widget.navigationShell.currentIndex);
                      },
                      destinations: [
                        NavigationDestination(icon: const Icon(AppIcons.homeOutline), selectedIcon: const Icon(AppIcons.home), label: t.strings.navigation.home),
                        NavigationDestination(icon: const Icon(AppIcons.search), selectedIcon: const Icon(AppIcons.search), label: t.strings.navigation.explore),
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: unreadMessagesCount > 0,
                            label: Text(unreadMessagesCount > 99 ? '99+' : '$unreadMessagesCount'),
                            backgroundColor: AppColors.error,
                            child: const Icon(AppIcons.messages),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: unreadMessagesCount > 0,
                            label: Text(unreadMessagesCount > 99 ? '99+' : '$unreadMessagesCount'),
                            backgroundColor: AppColors.error,
                            child: const Icon(AppIcons.messages),
                          ),
                          label: t.strings.navigation.messages,
                        ),
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: unreadNotificationsCount > 0,
                            label: Text(unreadNotificationsCount > 99 ? '99+' : '$unreadNotificationsCount'),
                            backgroundColor: AppColors.error,
                            child: const Icon(AppIcons.bellOutline),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: unreadNotificationsCount > 0,
                            label: Text(unreadNotificationsCount > 99 ? '99+' : '$unreadNotificationsCount'),
                            backgroundColor: AppColors.error,
                            child: const Icon(AppIcons.bell),
                          ),
                          label: t.strings.navigation.notifications,
                        ),
                        NavigationDestination(icon: const Icon(AppIcons.userOutline), selectedIcon: const Icon(AppIcons.user), label: t.strings.navigation.profile),
                      ],
                    ),
                  ),

                  // İŞTE ÇÖZÜM BURADA:
                  // Sistem butonlarının olduğu alan kadar boşluk bırakıyoruz.
                  // Böylece ikonlar yukarı itiliyor ve butonların altında kalmıyor.
                  SizedBox(height: bottomPadding),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
