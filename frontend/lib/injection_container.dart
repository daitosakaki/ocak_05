import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:super_app/config/router/app_router.dart';
import 'package:super_app/core/network/dio_client.dart';
import 'package:super_app/core/network/interceptors/auth_interceptor.dart';
import 'package:super_app/core/network/interceptors/logging_interceptor.dart';
import 'package:super_app/core/network/network_info.dart';
import 'package:super_app/core/services/media_service.dart';
import 'package:super_app/core/storage/local_chat_storage.dart';
import 'package:super_app/core/storage/local_storage_service.dart';
import 'package:super_app/core/utils/key_manager_service.dart';
import 'package:super_app/core/utils/logger.dart';
import 'package:super_app/features/chat/data/datasources/chat_remote_datasource.dart';

// --- DOMAIN ENTITIES (FactoryParam için gerekli) ---
import 'package:super_app/features/social/domain/entities/post_entity.dart';

// --- FEATURE: AUTH ---
import 'package:super_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:super_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:super_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:super_app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/login_with_apple_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/login_with_google_usecase.dart';
import 'package:super_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_event.dart';
import 'package:super_app/features/auth/presentation/bloc/login/login_bloc.dart';

// --- FEATURE: SOCIAL (POSTS & FEED) ---
import 'package:super_app/features/social/data/datasources/post_remote_datasource.dart';
import 'package:super_app/features/social/data/repositories/post_repository_impl.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';

// UseCases (Social)
import 'package:super_app/features/social/domain/usecases/create_post_usecase.dart';
import 'package:super_app/features/social/domain/usecases/delete_post_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_main_feed_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_post_detail_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_post_thread_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_user_feed_usecase.dart';
import 'package:super_app/features/social/domain/usecases/reply_to_post_usecase.dart';
import 'package:super_app/features/social/domain/usecases/toggle_vote_usecase.dart';
import 'package:super_app/features/social/domain/usecases/vote_poll_usecase.dart';
import 'package:super_app/features/social/domain/usecases/repost_usecase.dart';
import 'package:super_app/features/social/domain/usecases/log_post_view_usecase.dart';
import 'package:super_app/features/social/domain/usecases/search_posts_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_trending_hashtags_usecase.dart';
import 'package:super_app/features/social/domain/usecases/get_post_replies_usecase.dart';

// Blocs & Cubits
import 'package:super_app/features/social/presentation/bloc/feed/feed_bloc.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_cubit.dart';
import 'package:super_app/features/social/presentation/bloc/search/search_bloc.dart';

// --- FEATURE: SOCIAL (NOTIFICATIONS) ---
import 'package:super_app/features/social/data/datasources/notification_remote_datasource.dart';
import 'package:super_app/features/social/data/repositories/notification_repository_impl.dart';
import 'package:super_app/features/social/presentation/bloc/notifications/notifications_bloc.dart';

// --- FEATURE: USER ---
import 'package:super_app/features/user/data/datasources/user_remote_datasource.dart';
import 'package:super_app/features/user/data/datasources/user_remote_datasource_impl.dart';
import 'package:super_app/features/user/data/repositories/user_repository_impl.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';
import 'package:super_app/features/user/domain/usecases/block_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/check_premium_status_usecase.dart';
import 'package:super_app/features/user/domain/usecases/delete_account_usecase.dart';
import 'package:super_app/features/user/domain/usecases/follow_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_followers_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_followings_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_my_bookmarks_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_my_profile_usecase.dart';
import 'package:super_app/features/user/domain/usecases/get_user_profile_usecase.dart';
import 'package:super_app/features/user/domain/usecases/report_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/toggle_bookmark_usecase.dart';
import 'package:super_app/features/user/domain/usecases/toggle_follow_user_usecase.dart';
import 'package:super_app/features/user/domain/usecases/update_profile_image_usecase.dart';
import 'package:super_app/features/user/domain/usecases/update_user_profile_usecase.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_bloc.dart';
import 'package:super_app/features/user/presentation/bloc/edit_profile/edit_profile_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Şifreleme anahtarlarını yükle veya oluştur
  await KeyManagerService().init();

  // Yerel sohbet veritabanını başlat (SQLite/Hive)

  sl.registerLazySingleton(() => LocalChatStorage());
  // ===========================================================================
  // 1. ROUTER & CORE (Network, Storage, Interceptors)
  // ===========================================================================
  sl.registerLazySingleton<AppRouter>(() => AppRouter(sl<AuthBloc>()));
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService());
  sl.registerLazySingleton<MediaService>(() => MediaServiceImpl());
  // 1.1 Interceptorları Kaydet
  sl.registerLazySingleton(() => LoggingInterceptor());

  sl.registerLazySingleton(
    () => AuthInterceptor(
      storageService: sl(), // LocalStorageService otomatik bulunur
      onSessionExpired: () {
        // Oturum düştüğünde yapılacak işlem
        try {
          if (sl.isRegistered<AuthBloc>()) {
            sl<AuthBloc>().add(AuthLogoutRequested());
          } else {
            Logger.e("AuthBloc kayıtlı değil, logout işlemi yapılamadı.");
          }
        } catch (e) {
          Logger.e("AuthBloc tetiklenemedi: $e");
        }
      },
    ),
  );

  // 1.2 DioClient Kaydet (Interceptor'ları inject et)
  sl.registerLazySingleton(() => DioClient(authInterceptor: sl(), loggingInterceptor: sl()));

  // 1.3 Firebase ve Dio Instance
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  // Repository'ler 'Dio' istediğinde DioClient içindeki hazır instance'ı ver.
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().instance);

  // ===========================================================================
  // 2. FEATURES - AUTH
  // ===========================================================================
  sl.registerLazySingleton(() => AuthBloc(checkAuthStatusUseCase: sl(), logoutUseCase: sl(), loginWithAppleUseCase: sl(), loginWithGoogleUseCase: sl()));
  sl.registerFactory(() => LoginBloc(loginUseCase: sl()));

  sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LoginWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => LoginWithAppleUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl(), localStorageService: sl()));

  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(firebaseAuth: sl(), dio: sl()));

  // ===========================================================================
  // 3. FEATURES - SOCIAL (POSTS & FEED)
  // ===========================================================================

  // --- BLOCS & CUBITS ---
  sl.registerFactory(() => FeedBloc(getMainFeedUseCase: sl()));
  sl.registerFactory(() => CreatePostCubit(createPostUseCase: sl(), mediaService: sl()));
  sl.registerFactory(
    () => PostDetailBloc(
      getPostDetailUseCase: sl(), // Detayları çekmek için
      getPostRepliesUseCase: sl(),
      replyToPostUseCase: sl(),
      getPostThreadUseCase: sl(),
    ),
  );

  sl.registerFactory(() => SearchBloc(userRepository: sl(), postRepository: sl()));

  // 🔥 ÖNEMLİ: PostItemCubit Parametreli Factory Olarak Kaydedilmeli
  // Her kart oluşturulduğunda PostEntity verisini alır.
  sl.registerFactoryParam<PostItemCubit, PostEntity, void>(
    (post, _) => PostItemCubit(post: post, toggleVoteUseCase: sl(), votePollUseCase: sl(), repostUseCase: sl(), toggleBookmarkUseCase: sl(), deletePostUseCase: sl()),
  );

  // --- USE CASES ---
  sl.registerLazySingleton(() => GetMainFeedUseCase(sl()));
  sl.registerLazySingleton(() => GetUserFeedUseCase(sl()));
  sl.registerLazySingleton(() => CreatePostUseCase(sl()));
  sl.registerLazySingleton(() => DeletePostUseCase(sl()));
  sl.registerLazySingleton(() => GetPostDetailUseCase(sl()));
  sl.registerLazySingleton(() => ReportUserUseCase(sl()));
  // Etkileşim UseCase'leri
  sl.registerLazySingleton(() => ToggleVoteUseCase(sl()));
  sl.registerLazySingleton(() => VotePollUseCase(sl()));
  sl.registerLazySingleton(() => RepostUseCase(sl()));
  sl.registerLazySingleton(() => GetPostThreadUseCase(sl()));
  sl.registerLazySingleton(() => ToggleBookmarkUseCase(sl()));
  sl.registerLazySingleton(() => LogPostViewUseCase(sl()));
  sl.registerLazySingleton(() => SearchPostsUseCase(sl()));
  sl.registerLazySingleton(() => GetTrendingHashtagsUseCase(sl()));
  sl.registerLazySingleton(() => GetPostRepliesUseCase(sl()));
  sl.registerLazySingleton(() => ReplyToPostUseCase(sl()));

  // --- REPOSITORIES ---
  sl.registerLazySingleton<PostRepository>(() => PostRepositoryImpl(remoteDataSource: sl()));

  // --- DATA SOURCES ---
  sl.registerLazySingleton<PostRemoteDataSource>(() => PostRemoteDataSourceImpl(dio: sl()));

  // ===========================================================================
  // 4. FEATURES - SOCIAL (NOTIFICATIONS)
  // ===========================================================================
  sl.registerFactory(() => NotificationsBloc(repository: sl()));
  sl.registerLazySingleton(() => NotificationRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<NotificationRemoteDataSource>(() => NotificationRemoteDataSourceImpl(dio: sl()));

  // ===========================================================================
  // 5. FEATURES - USER
  // ===========================================================================
  sl.registerFactory(() => ProfileBloc(getMyProfileUseCase: sl(), getUserProfileUseCase: sl(), toggleFollowUserUseCase: sl(), blockUserUseCase:  sl(), reportUserUseCase:  sl()));

  sl.registerFactory(() => EditProfileCubit(updateUserProfileUseCase: sl(), updateProfileImageUseCase: sl(), mediaService: sl()));

  // ===========================================================================
  // 6. FEATURES - CHAT
  // ===========================================================================

  // Data Source'u kaydet (DioClient otomatik olarak sl() ile buraya enjekte edilir)
  sl.registerLazySingleton(() => ChatRemoteDataSource(sl()));

  // User UseCases
  sl.registerLazySingleton(() => GetMyProfileUseCase(sl()));
  sl.registerLazySingleton(() => GetUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileImageUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));
  sl.registerLazySingleton(() => ToggleFollowUserUseCase(sl()));
  sl.registerLazySingleton(() => FollowUserUseCase(sl()));
  sl.registerLazySingleton(() => GetFollowersUseCase(sl()));
  sl.registerLazySingleton(() => GetFollowingsUseCase(sl()));
  sl.registerLazySingleton(() => BlockUserUseCase(sl()));
  sl.registerLazySingleton(() => GetMyBookmarksUseCase(sl()));
  sl.registerLazySingleton(() => CheckPremiumStatusUseCase(sl()));

  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(remoteDataSource: sl()));

  sl.registerLazySingleton<UserRemoteDataSource>(() => UserRemoteDataSourceImpl(dio: sl()));

  if (!sl.isRegistered<KeyManagerService>()) {
    sl.registerLazySingleton(() => KeyManagerService());
  }

  // LocalChatStorage'ı ChatCubit'e enjekte etmek için kaydetmelisin:
  if (!sl.isRegistered<LocalChatStorage>()) {
    sl.registerLazySingleton(() => LocalChatStorage());
  }
}
