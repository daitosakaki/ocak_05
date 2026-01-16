import 'package:flutter/material.dart';

class ToastService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Başarılı işlem mesajı (Yeşil)
  static void showSuccess(String message, {int? seconds}) {
    _showSnackBar(message, backgroundColor: Colors.greenAccent, icon: Icons.check_circle, seconds: seconds);
  }

  /// Hata mesajı (Kırmızı)
  static void showError(String message, {int? seconds}) {
    _showSnackBar(message, backgroundColor: Colors.redAccent, icon: Icons.error_outline, seconds: seconds);
  }

  /// Bilgilendirme/Uyarı mesajı (Turuncu/Mavi)
  static void showWarning(String message, {int? seconds}) {
    _showSnackBar(message, backgroundColor: Colors.yellow.shade700, icon: Icons.warning_amber_rounded, seconds: seconds);
  }

  static void _showSnackBar(String message, {required Color backgroundColor, required IconData icon, int? seconds}) {
    messengerKey.currentState?.removeCurrentSnackBar();

    messengerKey.currentState?.showSnackBar(
      SnackBar(
        elevation: 0,
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.only(left: 4, right: 4),
        duration: Duration(seconds: seconds ?? 3),
      ),
    );
  }
}
