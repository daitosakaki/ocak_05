import 'dart:async';
import 'dart:developer';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/firebase_options.dart';

import 'core/localization/language_manager.dart';
import 'injection_container.dart' as di; // Dependency Injection

/// Uygulamanın başlatılma (hazırlık) mantığı
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  // Özel Hata Yönetimi (Bloc & Flutter)
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  Bloc.observer = AppBlocObserver();

  // Asenkron Başlatmalar (ZoneGuard içinde güvenle çalışır)
  await runZonedGuarded(
    () async {
      // Flutter Engine Bağlantısı
      WidgetsFlutterBinding.ensureInitialized();
      // Dependency Injection (GetIt) Kurulumu
      await di.init();
      // Initialize the language manager for localization.
      LanguageManager.init();
      // Firebase Başlatma
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
        providerApple: const AppleDebugProvider(),
      );

      // Dil Ayarları (Cihaz dilini algıla)
      LocaleSettings.useDeviceLocale();

      // Uygulamayı Başlat
      runApp(TranslationProvider(child: await builder()));
    },
    (error, stackTrace) {
      // Burada Crashlytics'e log atılabilir
      log('CRITICAL ERROR: $error', stackTrace: stackTrace);
    },
  );
}

/// Bloc durum değişikliklerini konsola yazan gözlemci
class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // Debug modunda state değişimlerini logla
    if (kDebugMode) {
      log('BLOC: ${bloc.runtimeType} -> $change');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('BLOC ERROR: ${bloc.runtimeType}', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
