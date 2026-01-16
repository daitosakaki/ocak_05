import 'package:flutter/material.dart';
import 'package:super_app/shared/widgets/keep_alive_wrapper.dart';
import 'package:super_app/shared/widgets/secure_image.dart';

class PostMediaCarousel extends StatelessWidget {
  final List<String> mediaUrls;

  const PostMediaCarousel({super.key, required this.mediaUrls});

  @override
  Widget build(BuildContext context) {
    if (mediaUrls.isEmpty) return const SizedBox.shrink();

    // Tek Resim
    if (mediaUrls.length == 1) {
      return _buildImage(mediaUrls.first, height: 400);
    }

    // ValueNotifier kullanarak sadece sayaç kısmını güncelleyeceğiz.
    // Tüm widget'ı yeniden build etmeye gerek yok.
    final ValueNotifier<int> currentIndexNotifier = ValueNotifier<int>(0);

    return SizedBox(
      height: 400,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            itemCount: mediaUrls.length,
            onPageChanged: (index) => currentIndexNotifier.value = index,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: KeepAliveWrapper(
                  child: _buildImage(mediaUrls[index], height: 400),
                ),
              );
            },
          ),

          // Sayaç İndikatörü
          Positioned(
            top: 12,
            right: 12,
            child: ValueListenableBuilder<int>(
              valueListenable: currentIndexNotifier,
              builder: (context, value, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${value + 1}/${mediaUrls.length}",
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String url, {required double height}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SecureImage(
        imageUrl: url,
        fit: BoxFit.cover,
        height: height,
        width: double.infinity,
      ),
    );
  }
}