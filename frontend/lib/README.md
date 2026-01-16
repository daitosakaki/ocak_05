lib/
├── main.dart                               # Uygulamanın giriş noktası (Runner)
├── bootstrap.dart                          # Hata yakalama ve başlatma mantığı
├── injection_container.dart                # 💉 Dependency Injection (GetIt - Service Locator)
├── super_app.dart                          # MaterialApp / AppRouter tanımlaması
│
├── i18n/                                   # 🌍 Slang Dil Dosyaları
│   ├── strings.i18n.json                   # Ana (İngilizce)
│   ├── strings_tr.i18n.json                # Türkçe
│   └── strings.g.dart                      # Slang tarafından oluşturulan dosya
│
├── config/                                 # Uygulama Konfigürasyonları
│   ├── app_config.dart                     # Environment (Dev, Prod) ayarları
│   ├── theme/                              # Temalar (Light/Dark)
│   │   ├── app_theme.dart
│   │   ├── color_schemes.dart
│   │   └── text_themes.dart
│   └── router/                             # 🧭 GoRouter Rotaları
│       ├── app_router.dart                 # Ana Router yapılandırması
│       └── app_routes.dart                 # Rota isimleri (String sabitler)
│       └── go_router_refresh_stream.dart   # 
├── core/
│   ├── constants/
│   │   ├── api_constants.dart              # Backend Endpointleri
│   │   ├── asset_constants.dart            # Resim/Icon yolları
│   │   └── app_constants.dart              # Genel sabitler
│   │   └── app_colors.dart                 # Renk sabitler
│   │
│   ├── error/                              # Hata Yönetimi
│   │   ├── exceptions.dart                 # ServerException, CacheException
│   │   ├── failures.dart                   # UI'a dönecek anlamlı hatalar
│   │   └── error_handler.dart              # Dio hata yakalayıcı
│   │
│   ├── network/                            # 🌐 Ağ Katmanı (Dio)
│   │   ├── dio_client.dart                 # Base URL, Timeout ayarları
│   │   ├── interceptors/
│   │   │   ├── auth_interceptor.dart       # Her isteğe Token ekleyen yapı
│   │   │   └── logging_interceptor.dart    # Loglama
│   │   └── network_info.dart               # İnternet bağlantı kontrolü
│   │
│   ├── usecase/                            # Base UseCase
│   │   └── usecase.dart                    # Future<Either<Failure, Type>> call()
│   │
│   ├── utils/                              # Yardımcılar
│   │   ├── date_formatter.dart             # MongoDB ISO Date -> "2 dk önce"
│   │   ├── extensions/                     # Dart extensions (String, Context vb.)
│   │   ├── validators.dart                 # Form kontrolleri
│   │   └── device_utils.dart               # Ekran boyutu, platform kontrolleri
│   │
│   └── storage/                            # Yerel Kayıt
│       └── local_storage_service.dart      # FlutterSecureStorage & Hive wrapper
├── shared/
│   ├── widgets/                            # 🎨 Aptal (Stateless) Widgetlar
│   │   ├── buttons/                        # PrimaryButton, TextButton
│   │   ├── inputs/                         # CustomTextField, SearchBar
│   │   ├── dialogs/                        # Alert, Confirm, Loading Dialogs
│   │   ├── images/                         # CachedNetworkImage wrapper
│   │   └── indicators/                     # LoadingIndicator, ErrorWidget
│   │
│   └── components/                         # Biraz daha akıllı, kompleks yapılar
│       ├── user_avatar.dart                # Profil resmi yuvarlama vb.
│       ├── video_player/                   # Custom Video Player (video_player paketi)
│       └── empty_state.dart                # "Veri yok" ekranı
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/                # Firebase Auth & Backend API
│   │   │   ├── models/                     # UserModel (User.ts karşılığı)
│   │   │   └── repositories/               # AuthRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/                   # UserEntity
│   │   │   ├── repositories/               # AuthRepository Interface
│   │   │   └── usecases/                   # Login, Register, Logout, ForgotPassword
│   │   └── presentation/
│   │       ├── bloc/                       # AuthBloc (Global State), LoginCubit
│   │       └── pages/                      # LoginPage, RegisterPage, OnboardingPage
│   ├── social/
│   │   ├── data/
│   │   │   ├── datasources/                # API Çağrıları
│   │   │   │   └── social_remote_datasource.dart
│   │   │   ├── models/                     # JSON dönüşümleri
│   │   │   │   ├── post_model.dart         # Post.ts
│   │   │   │   ├── vote_model.dart         # Vote.ts
│   │   │   │   └── post_view_model.dart    # PostView.ts
│   │   │   └── repositories/               # Köprü
│   │   │       └── social_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/                   # MongoDB şemalarınızın UI'da kullanılacak saf halleri
│   │   │   │   ├── post_entity.dart
│   │   │   │   └── ...
│   │   │   ├── repositories/               # Soyut arayüzler
│   │   │   │   └── social_repository.dart
│   │   │   └── usecases/                   # Tekil iş parçacıkları
│   │   │       ├── get_feed_usecase.dart
│   │   │       ├── create_post_usecase.dart
│   │   │       ├── toggle_vote_usecase.dart
│   │   │       └── log_post_view_usecase.dart
│   │   └── presentation/                   # Bloc & UI
│   │       ├── bloc/                       # State Management
│   │       │   ├── feed/                   # FeedBloc (Infinite Scroll)
│   │       │   └── post_detail/            # PostDetailBloc
│   │       ├── widgets/                    # Parçalanmış UI Bileşenleri
│   │       │   ├── post_card.dart          # Karmaşık Post Kartı Tasarımı
│   │       │   ├── post_header.dart        # Yazarın resmi, adı, kullanıcı adı ve gönderi zamanı
│   │       │   ├── post_body.dart          # Metin içeriği
│   │       │   ├── post_media_carousel.dart# extended_image paketi ile resimleri kaydırmalı gösteren yapı.
│   │       │   ├── post_action_bar.dart    # Cevapla, tekrarla, like, dislike butonları
│   │       │   ├── post_video_player.dart  # video_player paketi ile video oynatıcı
│   │       │   └── post_stats_display.dart:# Görüntülenme sayısı
│   │       └── pages/                      # Ekranlar
│   │           ├── feed_page.dart
│   │           ├── post_detail_page.dart
│   │           └── create_post_page.dart
│   ├── profile/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── bookmark_model.dart     # Bookmark.ts
│   │   │   └── ...
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       ├── get_user_profile_usecase.dart
│   │   │       ├── get_bookmarks_usecase.dart
│   │   │       └── toggle_bookmark_usecase.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── profile_bloc.dart
│   │       │   └── bookmarks_bloc.dart
│   │       └── pages/
│   │           ├── profile_page.dart
│   │           ├── edit_profile_page.dart
│   │           └── bookmarks_page.dart
│   ├── safety/
│   │   ├── data/
│   │   │   └── models/
│   │   │       └── report_model.dart       # Report.ts
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── create_report_usecase.dart
│   │   └── presentation/
│   │       └── dialogs/
│   │           └── report_dialog.dart      # Modal Bottom Sheet olarak açılır
│   ├── subscription/
│   │   ├── data/
│   │   │   └── datasources/
│   │   │       └── revenue_cat_service.dart
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       ├── purchase_package_usecase.dart
│   │   │       └── check_subscription_status_usecase.dart
│   │   └── presentation/
│   │       └── pages/
│   │           └── paywall_page.dart       # Premium satın alma ekranı