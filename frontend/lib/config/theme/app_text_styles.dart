import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart' show AppColors;

class AppTextStyles {
  static TextStyle get _textStyle => GoogleFonts.notoSans();

  // --- BAŞLIKLAR (Headings) ---

  /// Büyük Başlıklar (Örn: Giriş Ekranı, Büyük Bannerlar)
  static TextStyle get displayLarge => _textStyle.copyWith(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
  );

  /// Sayfa Başlıkları (Örn: AppBar Başlığı)
  static TextStyle get displayMedium =>
      _textStyle.copyWith(fontSize: 45, fontWeight: FontWeight.w400);

  /// Alt Başlıklar / Kullanıcı Adları (Örn: Post üzerindeki isim)
  static TextStyle get displaySmall =>
      _textStyle.copyWith(fontSize: 36, fontWeight: FontWeight.w400);

  // --- GÖVDE METİNLERİ (Body) ---

  /// Ana İçerik Metni (Örn: Post içeriği)
  /// Okunabilirliği artırmak için height (satır aralığı) eklendi.
  static TextStyle get bodyLarge => _textStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
  );

  /// Standart Metin (Örn: Açıklamalar, Ayarlar)
  static TextStyle get bodyMedium => _textStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
  );

  /// Küçük Metin (Örn: Tarih, Alt bilgiler)
  static TextStyle get bodySmall => _textStyle.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
  );

  // --- LABEL (Etiketler: Buton Yazıları, Tarih, Saat, Küçük Uyarılar) ---
  //  Okunabilirliği artırmak için height (satır aralığı) eklendi.
  static TextStyle get labelLarge => _textStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  /// Standart Metin (Örn: Açıklamalar, Ayarlar)
  static TextStyle get labelMedium => _textStyle.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  /// Küçük Metin (Örn: Tarih, Alt bilgiler)
  static TextStyle get labelSmall => _textStyle.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  // --- TITLE (Alt Başlıklar: Post Kartındaki İsimler, Dialog Başlıkları) ---
  //  Okunabilirliği artırmak için height (satır aralığı) eklendi.
  static TextStyle get titleLarge => _textStyle.copyWith(
      fontSize: 22, fontWeight: FontWeight.w500
  );

  /// Standart Metin (Örn: Açıklamalar, Ayarlar)
  static TextStyle get titleMedium => _textStyle.copyWith(
      fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15
  );

  /// Küçük Metin (Örn: Tarih, Alt bilgiler)
  static TextStyle get titleSmall => _textStyle.copyWith(
      fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1
  );

  // --- ÖZEL KULLANIMLAR ---

  /// Buton Metinleri
  static TextStyle get button => _textStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
    color: Colors.white,
  );

  /// Etiketler / Handle (@kullaniciadi)
  static TextStyle get caption => _textStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondaryLight, // Gri ton
  );

  /// Para Birimi / Sayısal Değerler (Tabular Figures özelliği ile hizalı sayılar)
  static TextStyle get moneyStyle => _textStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFeatures: [const FontFeature.tabularFigures()],
  );
}
