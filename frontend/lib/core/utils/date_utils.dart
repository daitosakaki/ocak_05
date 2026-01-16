// Enum'ı buraya taşıyoruz ki her yerden erişilebilsin
enum DurationUnit { minutes, hours, days }

class DateUtilsHelper {

  /// Verilen birim ve değeri dakikaya çevirir.
  static int convertToMinutes(int value, DurationUnit unit) {
    switch (unit) {
      case DurationUnit.minutes:
        return value;
      case DurationUnit.hours:
        return value * 60;
      case DurationUnit.days:
        return value * 24 * 60;
    }
  }

  /// (Opsiyonel) Dakikayı okunaklı metne çeviren yardımcı (UI için)
  /// Örn: 90 -> "1 Saat 30 Dakika"
  static String formatDuration(int totalMinutes) {
    if (totalMinutes < 60) {
      return "$totalMinutes Dakika";
    } else if (totalMinutes < 1440) { // 24 saatten az
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      return minutes == 0 ? "$hours Saat" : "$hours Saat $minutes Dakika";
    } else {
      final days = totalMinutes ~/ 1440;
      final remainingMinutes = totalMinutes % 1440;
      if (remainingMinutes == 0) return "$days Gün";

      // Gün + Saat gösterimi (Dakika detayına girmeden)
      final hours = remainingMinutes ~/ 60;
      return hours == 0 ? "$days Gün" : "$days Gün $hours Saat";
    }
  }

  static String getRemainingTime(DateTime? endsAt) {
    if (endsAt == null) return "";

    final now = DateTime.now();
    if (now.isAfter(endsAt)) {
      return "Sona erdi";
    }

    final difference = endsAt.difference(now);

    if (difference.inDays > 0) {
      return "${difference.inDays} gün kaldı";
    } else if (difference.inHours > 0) {
      return "${difference.inHours} saat kaldı";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes} dakika kaldı";
    } else {
      return "Sona ermek üzere";
    }
  }
}