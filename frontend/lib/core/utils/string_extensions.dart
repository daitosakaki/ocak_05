extension StringExtensions on String {
  /// İlk harfi büyütür, geri kalanını olduğu gibi bırakır.
  /// Örnek: "video" -> "Video"
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}