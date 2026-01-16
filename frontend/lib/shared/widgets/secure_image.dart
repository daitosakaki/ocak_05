import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/storage/local_storage_service.dart';
import 'package:super_app/core/utils/logger.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class SecureImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;

  const SecureImage({super.key, required this.imageUrl, this.fit, this.width, this.height});

  String _getStableCacheKey(String url) {
    try {
      final uri = Uri.parse(url);
      // Query parametrelerini (soru işaretinden sonrasını) atıyoruz.
      return "${uri.scheme}://${uri.host}${uri.path}";
    } catch (e) {
      // Parse edilemezse (örn: localhost stringi) fallback olarak kendisini dön.
      return url.split('?').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Cache key'i hesapla (Değişken parametrelerden arındırılmış)
    final String stableCacheKey = _getStableCacheKey(imageUrl);
    Logger.d("Stable Cache Key: $stableCacheKey");
    final int memCacheWidth;
    if (width != null && width!.isFinite) {
      memCacheWidth = (width! * 2).toInt();
    } else {
      memCacheWidth = 1080; // Varsayılan kalite
    }
    final token = LocalStorageService().accessTokenSync;
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      memCacheWidth: memCacheWidth,
      fit: fit,
      cacheKey: stableCacheKey,
      // Animasyonları kapattık (Hız için)
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholderFadeInDuration: Duration.zero,
      // DÜZELTME 2: Token varsa Header'a ekliyoruz
      httpHeaders: token != null ? {"Authorization": "Bearer $token"} : null,
      placeholder: (context, url) => Container(color: Colors.grey.shade200, child: const AppIndicator()),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image, color: AppColors.subtitleGrey),
      ),
    );
  }
}
