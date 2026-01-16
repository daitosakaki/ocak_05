import 'package:super_app/core/localization/generated/strings.g.dart';

class Validators {
  // Regex Desenleri
  static final RegExp _emailRegExp = RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');

  // İsterseniz şifre karmaşıklığı için bunu kullanabilirsiniz
  // static final RegExp _passwordRegExp = RegExp(
  //   r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{6,}$',
  // );

  /// Zorunlu alan kontrolü
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return t.strings.auth.errors.required_field;
    }
    return null;
  }

  /// E-posta kontrolü
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return t.strings.auth.errors.required_field;
    }
    if (!_emailRegExp.hasMatch(value)) {
      return t.strings.auth.errors.invalid_email;
    }
    return null;
  }

  /// Şifre kontrolü
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return t.strings.auth.errors.required_field;
    }
    if (value.length < 6) {
      return t.strings.auth.errors.short_password;
    }
    return null;
  }

  /// Kullanıcı adı kontrolü
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return t.strings.auth.errors.required_field;
    }
    if (value.length < 3) {
      return t.strings.auth.errors.username_min_length;
    }
    if (value.contains(' ')) {
      return t.strings.auth.errors.username_no_spaces;
    }
    return null;
  }
}
