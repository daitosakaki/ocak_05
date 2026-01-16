import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius});

  final UserEntity user;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.userProfilePath(user.id)),
      child: user.profileImage == null
          // 1. DURUM: Profil resmi HİÇ YOKSA (Backend'den null geldiyse) -> Baş harfi göster
          ? CircleAvatar(
              radius: radius ?? AppConstants.avatarRadius,
              child: Text(user.username[0].toUpperCase()),
            )
          // 2. DURUM: Profil resmi VARSA -> Cache mekanizmasını devreye sok
          : CachedNetworkImage(
              imageUrl: user.profileImage!,
              // A. Resim Başarıyla Yüklendiğinde:
              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: (radius ?? AppConstants.avatarRadius) / 2,
                backgroundImage:
                    imageProvider, // Cache'lenmiş resim sağlayıcısı
              ),

              // B. Resim Yüklenirken (Loading):
              placeholder: (context, url) => CircleAvatar(
                radius: (radius ?? AppConstants.avatarRadius) / 2,
                backgroundColor: Colors.grey[200],
                child: const CircularProgressIndicator.adaptive(),
              ),

              // C. Resim Yüklenemezse (Error - Link kırık vs.):
              errorWidget: (context, url, error) => CircleAvatar(
                radius: (radius ?? AppConstants.avatarRadius) / 2,
                backgroundColor: Colors.grey[200],
                child: const Icon(Icons.error, color: Colors.grey),
                // İstersen burada da baş harfi gösterebilirsin:
                // child: Text(post.author.username[0].toUpperCase()),
              ),
            ),
    );
  }
}
