# super_app

A new bitimsiz project.

super_app_project/
├── .git/                               # Versiyon kontrol (Otomatik oluşur)
├── .github/                            # CI/CD Otomasyonu
│   └── workflows/
│       ├── flutter_build.yml           # Mobil uygulama derleme iş akışı
│       └── backend_deploy.yml          # Backend deploy iş akışı
├── .vscode/                            # Editör ayarları
│   ├── launch.json                     # Debug başlatma ayarları
│   └── settings.json                   # Proje özelindeki kurallar
├── docker-compose.yml                  # Tüm servisleri (App, DB, Redis) başlatıcı
├── nginx.conf                          # Load Balancer / Reverse Proxy
├── .gitignore                          # Git dışı bırakılacaklar
├── README.md                           # Proje dökümantasyonu
│
├── mobile/                             # --- FLUTTER FRONTEND ---
│   ├── android/                        # Android native dosyaları
│   ├── ios/                            # iOS native dosyaları
│   ├── assets/                         # Statik varlıklar
│   │   ├── fonts/
│   │   ├── icons/
│   │   ├── images/
│   │   ├── translations/               # .arb dil dosyaları
│   │   └── env/                        # Ortam değişkenleri (.env.dev, .env.prod)
│   ├── analysis_options.yaml           # Kod kalitesi kuralları
│   ├── l10n.yaml                       # Yerelleştirme ayarı
│   ├── pubspec.yaml                    # Flutter paketleri
│   └── lib/
│       ├── main_dev.dart               # Dev ortamı girişi
│       ├── main_prod.dart              # Prod ortamı girişi
│       ├── app.dart                    # Ana Widget
│       ├── app_bloc_observer.dart      # State loglama
│       ├── config/                     # Yapılandırma
│       │   ├── routes/                 # Rotalama (GoRouter)
│       │   │   ├── app_router.dart
│       │   │   └── route_names.dart
│       │   ├── theme/                  # Tema
│       │   │   ├── app_theme.dart
│       │   │   └── app_colors.dart
│       │   └── flavor/                 # Ortam config
│       │       └── flavor_config.dart
│       ├── core/                       # Çekirdek (Ortak) Katman
│       │   ├── constants/              # Sabitler
│       │   ├── di/                     # Dependency Injection (GetIt)
│       │   ├── error/                  # Hata yönetimi (Failures)
│       │   ├── network/                # Ağ katmanı (Dio)
│       │   │   ├── dio_client.dart
│       │   │   └── interceptors.dart
│       │   ├── storage/                # Yerel depolama
│       │   ├── usecases/               # UseCase arayüzü
│       │   ├── utils/                  # Yardımcılar (Date, String ext)
│       │   └── widgets/                # Ortak UI bileşenleri
│       └── features/                   # Özellikler (Modüller)
│           ├── auth/                   # [Auth Modülü]
│           │   ├── data/
│           │   │   ├── datasources/    # Remote/Local veri kaynakları
│           │   │   ├── models/         # API modelleri
│           │   │   └── repositories/   # Repo implementasyonu
│           │   ├── domain/
│           │   │   ├── entities/       # İş nesneleri
│           │   │   ├── repositories/   # Repo arayüzleri
│           │   │   └── usecases/       # İş mantığı birimleri
│           │   └── presentation/
│           │       ├── bloc/           # State management
│           │       ├── pages/          # Ekranlar
│           │       └── widgets/        # Modüle özel widgetlar
│           ├── wallet/                 # [Cüzdan Modülü]
│           │   ├── data/
│           │   ├── domain/
│           │   └── presentation/
│           └── home/                   # [Ana Sayfa Modülü]
│               └── presentation/
│
└── backend/                            # --- NODE.JS BACKEND ---
    ├── Dockerfile                      # Backend imaj dosyası
    ├── .dockerignore
    ├── .env.example                    # Örnek çevre değişkenleri
    ├── package.json                    # Node paketleri
    ├── .eslintrc.json                  # Lint kuralları
    └── src/
        ├── app.js                      # Express yapılandırması
        ├── server.js                   # Sunucu başlatıcı
        ├── config/                     # Ayarlar
        │   ├── index.js                # Env yükleyici
        │   ├── database.js             # MongoDB bağlantısı
        │   ├── logger.js               # Loglama
        │   └── redis.js                # Redis bağlantısı
        ├── loaders/                    # Başlangıç yükleyicileri
        │   ├── index.js
        │   ├── express.js
        │   └── mongoose.js
        ├── api/                        # API Katmanı
        │   ├── middlewares/            # Ara yazılımlar (Auth, Validation)
        │   ├── routes/                 # Endpoint tanımları
        │   │   ├── auth.route.js
        │   │   ├── user.route.js
        │   │   └── wallet.route.js
        │   └── controllers/            # İstek karşılayıcılar
        ├── models/                     # Veritabanı Şemaları (Mongoose)
        │   ├── user.model.js
        │   └── transaction.model.js
        ├── services/                   # İş Mantığı (Business Logic)
        │   ├── auth.service.js
        │   └── wallet.service.js
        ├── jobs/                       # Arka Plan İşleri
        │   ├── email.job.js
        │   └── cron_jobs.js
        ├── subscribers/                # Olay Dinleyicileri (Events)
        │   └── user.events.js
        └── utils/                      # Yardımcı araçlar
        ├── AppError.js
        └── jwtHelper.js
    
