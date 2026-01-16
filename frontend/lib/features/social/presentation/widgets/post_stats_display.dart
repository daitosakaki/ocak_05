import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import '../../domain/entities/post_entity.dart';

class PostStatsDisplay extends StatelessWidget {
  final PostStatsEntity stats;

  const PostStatsDisplay({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (stats.likesCount > 0)
          Text(
            "${stats.likesCount} Beğeni",
            style: TextStyle(color: AppColors.subtitleGrey, fontSize: 13),
          ),
        if (stats.likesCount > 0 && stats.repliesCount > 0)
          Text(" • ", style: TextStyle(color: AppColors.subtitleGrey)),
        if (stats.repliesCount > 0)
          Text(
            "${stats.repliesCount} Yorum",
            style: TextStyle(color: AppColors.subtitleGrey, fontSize: 13),
          ),

        const Spacer(),

        if (stats.viewsCount > 0)
          Text(
            "${stats.viewsCount} Görüntülenme",
            style: TextStyle(color: AppColors.subtitleGrey, fontSize: 13),
          ),
      ],
    );
  }
}