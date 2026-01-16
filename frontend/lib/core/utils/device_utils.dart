import 'dart:io'; // Platform kontrolü için
import 'package:device_info_plus/device_info_plus.dart'; // Cihaz bilgisi için
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:url_launcher/url_launcher.dart';

class DeviceUtils {
  /// Klavyeyi kapatır
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  /// Ekran genişliği
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Ekran yüksekliği
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// StatusBar yüksekliği
  static double getStatusBarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  /// URL açma (Webview veya Tarayıcı)
  static Future<void> launchUrlString(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw '${t.strings.general.error}: $url';
    }
  }

  /// Durum çubuğu rengini değiştirir
  static void setStatusBarColor(Color color) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: color),
    );
  }

  static Future<Map<String, dynamic>> getDetailedDeviceInfo() async {
    final deviceInfoPlugin = DeviceInfoPlugin();

    try {
      if (Platform.isLinux) {
        final deviceInfo = await deviceInfoPlugin.linuxInfo;
        return deviceInfo.data;
      } else if (Platform.isAndroid) {
        final deviceInfo = await deviceInfoPlugin.androidInfo;
        return deviceInfo.data;
      } else if (Platform.isIOS) {
        final deviceInfo = await deviceInfoPlugin.iosInfo;
        return deviceInfo.data;
      } else if (Platform.isWindows) {
        final deviceInfo = await deviceInfoPlugin.windowsInfo;
        return deviceInfo.data;
      } else if (Platform.isMacOS) {
        final deviceInfo = await deviceInfoPlugin.macOsInfo;
        return deviceInfo.data;
      }
    } catch (e) {
      debugPrint("Cihaz bilgisi alınırken hata: $e");
    }

    // Hata durumunda veya Web/Linux ise basit bir map dön
    return {
      'platform': Platform.operatingSystem,
      'version': Platform.operatingSystemVersion,
      'error': 'Could not fetch detailed info',
    };
  }
}
