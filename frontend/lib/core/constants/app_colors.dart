import 'package:flutter/material.dart';

class AppColors {
  // --- ANA MARKA RENKLERİ
  static const Color primary = Color(0xFFFFC107);
  static Color primaryWithTransparency = Color(0xFFFFC107).withAlpha(32);
  static const Color secondary = Color(0xFF14171A);
  static const Color subtitleGrey = Color(0xFF757575);

  // --- DARK MODE ÖZEL RENKLERİ (Resimdeki Sarı/Siyah Konsepti) ---
  static const Color primaryDark = Color(0xFFFFC107);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // --- AKSİYON RENKLERİ ---
  static const Color error = Color(0xFFE0245E);
  static const Color success = Color(0xFF17BF63);
  static const Color warning = Color(0xFFFFAD1F);

  // --- LIGHT MODE BACKGROUNDS ---
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF7F9FA);
  static const Color scaffoldLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE1E8ED);

  // --- DARK MODE BACKGROUNDS ---
  static const Color scaffoldDark = Color(0xFF121212);
  static const Color borderDark = Color(0xFF333333);

  // --- METİN RENKLERİ ---
  static const Color textPrimaryLight = Color(0xFF14171A);
  static const Color textSecondaryLight = Color(0xFF657786);

  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFAAAAAA);

  static const Color verified = Colors.blue;
}
