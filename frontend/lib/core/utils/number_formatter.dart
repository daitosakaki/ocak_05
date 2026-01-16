import '../localization/generated/strings.g.dart';

class NumberFormatter {
  static String compact(int number) {
    bool isTurkish = LocaleSettings.currentLocale.languageCode == 'tr';

    if (number < 1000) {
      return number.toString();
    } else if (number < 1000000) {
      double result = number / 1000;
      return "${_format(result, isTurkish)}${t.strings.numbers.k}";
    } else if (number < 1000000000) {
      double result = number / 1000000;
      return "${_format(result, isTurkish)}${t.strings.numbers.m}";
    } else {
      double result = number / 1000000000;
      return "${_format(result, isTurkish)}${t.strings.numbers.b}";
    }
  }

  static String _format(double n, bool isTurkish) {
    String s = n.toStringAsFixed(1);

    if (s.endsWith(".0")) {
      s = s.substring(0, s.length - 2);
    }

    if (isTurkish) {
      return s.replaceAll('.', ',');
    }

    return s;
  }
}
