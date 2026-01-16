import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/config/router/go_router_refresh_stream.dart';

// Bloc & State Imports
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_state.dart';
import 'package:super_app/features/chat/presentation/pages/chat_list_page.dart';
import 'package:super_app/features/social/presentation/pages/post_thread_page.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_bloc.dart';
import 'package:super_app/features/user/presentation/bloc/edit_profile/edit_profile_cubit.dart';

// Page Imports
import 'package:super_app/features/auth/presentation/pages/login_page.dart';
import 'package:super_app/features/auth/presentation/pages/register_page.dart';
import 'package:super_app/features/auth/presentation/pages/splash_page.dart';
import 'package:super_app/features/social/presentation/pages/create_post_page.dart';
import 'package:super_app/features/social/presentation/pages/feed_page.dart';
import 'package:super_app/features/social/presentation/pages/notifications_page.dart';
import 'package:super_app/features/social/presentation/pages/post_detail_page.dart';
import 'package:super_app/features/social/presentation/pages/search_page.dart';
import 'package:super_app/features/user/presentation/pages/profile/edit_profile_page.dart';
import 'package:super_app/features/user/presentation/pages/profile/my_profile_page.dart';
import 'package:super_app/features/user/presentation/pages/profile/user_profile_page.dart';

import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/components/main_wrapper.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  final AuthBloc _authBloc;

  AppRouter(this._authBloc);

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(_authBloc.stream),

    routes: [
      // --- PUBLIC ROUTES ---
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),

      // --- ANA UYGULAMA (Bottom Navigation - ShellRoute) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapper(navigationShell: navigationShell);
        },
        branches: [
          // 1. HOME
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const FeedPage(),
              ),
            ],
          ),
          // 2. EXPLORE
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const SearchPage(),
              ),
            ],
          ),
          // 3. MESSAGES
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (context, state) => ChatListPage(currentUserId:sl<AuthBloc>().state.user!.id),

              ),
            ],
          ),
          // 4. NOTIFICATIONS
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
          // 5. PROFILE
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ProfileBloc>(),
                  child: const MyProfilePage(),
                ),
              ),
            ],
          ),
        ],
      ),

      // --- GLOBAL SAYFALAR (Bottom Bar Görünmez) ---
      GoRoute(
        path: '/create-post', // Rotanızın yolu
        name: AppRoutes.createPost, // Eğer isim kullanıyorsanız
        parentNavigatorKey: _rootNavigatorKey, // <--- BU SATIRI EKLEYİN
        pageBuilder: (context, state) {
          // Sayfanın aşağıdan yukarı kayarak açılmasını istiyorsanız (Modal efekti):
          return const MaterialPage(
            fullscreenDialog: true,
            child: CreatePostPage(),
          );
        },
      ),
      // 1. Post Detay
      GoRoute(
        path: AppRoutes.postDetail, // '/post/:postId'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostDetailPage(postId: postId);
        },
      ),
      /*
      GoRoute(
        path: AppRoutes.postThread, // '/post/:postId'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostThreadPage(postId: postId);
        },
      ),

       */
      GoRoute(
        path: AppRoutes.postThread, // '/post/:postId'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostThreadPage(postId: postId);
        },
      ),
      // 2. Başka Kullanıcı Profili
      GoRoute(
        path: AppRoutes.userProfile, // '/user/:userId'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          // Kullanıcı profil sayfası için (UserProfilePage widget'ının var olduğunu varsayıyoruz)
          return BlocProvider(
            create: (_) => sl<ProfileBloc>(), // Yeni bir bloc instance
            child: UserProfilePage(userId: userId),
          );
        },
      ),

      // 3. Ayarlar
      GoRoute(
        path: AppRoutes.settings, // '/settings'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text("Ayarlar")),
            body: const Center(child: Text("Ayarlar Sayfası Yapım Aşamasında")),
          );
        },
      ),

      // 4. Profil Düzenle
      GoRoute(
        path: AppRoutes.editProfile, // '/edit-profile'
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final currentUser = _authBloc.state.user;

          if (currentUser == null) {
            return const Scaffold(body: Center(child: Text("Hata: Kullanıcı verisi yok")));
          }

          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<EditProfileCubit>()),
              // Mevcut ProfileBloc'u buraya taşıyoruz ki sayfa kapandığında güncelleme yapabilelim
              BlocProvider.value(value: sl<ProfileBloc>()),
            ],
            child: EditProfilePage(user: currentUser),
          );
        },
      ),

      // 5. Post Oluştur (Modal)
      GoRoute(
        path: AppRoutes.create,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          return const MaterialPage(
            fullscreenDialog: true,
            child: CreatePostPage(),
          );
        },
      ),
      // Trend Topic Sonuçları Sayfası
      GoRoute(
        path: '/search-results', // Yeni path
        parentNavigatorKey: _rootNavigatorKey, // ÖNEMLİ: Bu sayede BottomBar'ın üzerine biner
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          // SearchPage'i parametre ile açıyoruz ama bu sefer root navigator'da
          return SearchResultsPage(query: query);
        },
      ),
    ],

    // --- GUARD (YÖNLENDİRME KONTROLÜ) ---
    redirect: (context, state) {
      final authState = _authBloc.state;
      final status = authState.status;

      // Durum belirsizse bekle
      if (status == AuthStatus.unknown) return null;

      final isAuth = status == AuthStatus.authenticated;
      final isSplash = state.matchedLocation == AppRoutes.splash;
      final isLoggingIn = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.onboarding;

      // Giriş yapmamış kullanıcıyı Login'e gönder
      if (!isAuth && !isLoggingIn) {
        return AppRoutes.login;
      }

      // Giriş yapmış kullanıcı giriş sayfalarına girmeye çalışırsa Ana Sayfaya gönder
      if (isAuth && (isLoggingIn || isSplash)) {
        return AppRoutes.home;
      }

      return null;
    },
  );
}