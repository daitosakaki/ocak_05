import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';

class RepostLabel extends StatelessWidget {
  final String reposterName;

  const RepostLabel({super.key, required this.reposterName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(AppIcons.repost, size: 14, color: AppColors.subtitleGrey),
          const SizedBox(width: 8),
          Text(
            "$reposterName tekrarladı",
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.subtitleGrey, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
