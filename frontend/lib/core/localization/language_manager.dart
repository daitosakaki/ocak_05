import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/strings.g.dart'; // Otomatik üretilen dosya

/// Dil yönetiminden sorumlu Singleton sınıf
class LanguageManager {
  // Singleton yapısı
  static final LanguageManager _instance = LanguageManager._internal();
  factory LanguageManager() => _instance;
  LanguageManager._internal();

  /// Uygulama başlarken çağrılır (main.dart içinde)
  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    LocaleSettings.useDeviceLocale(); // Cihaz dilini algıla
    // İleride buraya "Kayıtlı dili hafızadan okuma" kodu eklenecek (SharedPrefs)
  }

  /// Mevcut dili değiştirir (Örn: Ayarlar sayfasından)
  static void setLocale(AppLocale locale) {
    LocaleSettings.setLocale(locale);
  }

  /// Desteklenen diller
  static List<Locale> get supportedLocales => AppLocaleUtils.supportedLocales;

  /// Material App için delegeler
  static List<LocalizationsDelegate> get delegates => GlobalMaterialLocalizations.delegates;
}