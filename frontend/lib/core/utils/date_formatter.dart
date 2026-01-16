// MongoDB ISO Date -> "2 dk önce"

import 'package:super_app/core/localization/generated/strings.g.dart';

class DateFormatter {
  /// MongoDB'den gelen String tarihi (ISO 8601) alır ve UI dostu formata çevirir.
  /// Örnek: "Şimdi", "5 dk önce", "2 sa önce", "10 Eki 2023"
  static String toTimeAgo(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';

    final DateTime date = DateTime.parse(isoString).toLocal();
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return t.strings.general.time.just_now; // "Şimdi"
    } else if (difference.inMinutes < 60) {
      return t.strings.general.time.minutes_ago(count: difference.inMinutes); // "{count} dk önce"
    } else if (difference.inHours < 24) {
      return t.strings.general.time.hours_ago(count: difference.inHours); // "{count} sa önce"
    } else if (difference.inDays < 7) {
      return t.strings.general.time.days_ago(count: difference.inDays); // "{count} gün önce"
    } else {
      // Intl paketi olmadığı için basit formatlama: GG.AA.YYYY
      return '${_twoDigits(date.day)}.${_twoDigits(date.month)}.${date.year}';
    }
  }

  /// Videoların süresini (saniye) "MM:SS" formatına çevirir.
  static String formatDuration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    return '${_twoDigits(minutes)}:${_twoDigits(remainingSeconds)}';
  }

  /// Sayıların başına sıfır ekler (örn: 5 -> 05)
  static String _twoDigits(int n) {
    if (n >= 10) return '$n';
    return '0$n';
  }
}