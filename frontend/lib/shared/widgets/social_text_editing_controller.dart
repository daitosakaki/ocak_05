import 'package:flutter/material.dart';

/// 🛠️ KENDİ DETECTABLE CONTROLLER SINIFIMIZ
/// Paket kullanmadan Hashtag ve Mention'ları algılar.
class SocialTextEditingController extends TextEditingController {
  // Regex: # veya @ ile başlayan, ardından harf/rakam/altçizgi gelen kelimeler.
  // Türkçe karakter desteği için özel aralıklar eklendi.
  final RegExp _pattern = RegExp(r"(?<![\wğüşıöçĞÜŞİÖÇ])([@#][\wğüşıöçĞÜŞİÖÇ]+)");

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<InlineSpan> children = [];

    // Metni parçalara ayırıp analiz et
    text.splitMapJoin(
      _pattern,
      onMatch: (Match match) {
        // Eşleşen kısımlar (#hashtag veya @mention)
        final String matchText = match[0]!;
        children.add(
          TextSpan(
            text: matchText,
            style: style?.copyWith(
              color: Theme.of(context).colorScheme.primary, // Tema rengini kullan
              fontWeight: FontWeight.bold,
            ),
          ),
        );
        return "";
      },
      onNonMatch: (String nonMatch) {
        // Normal metin
        children.add(TextSpan(text: nonMatch, style: style));
        return "";
      },
    );

    return TextSpan(style: style, children: children);
  }
}