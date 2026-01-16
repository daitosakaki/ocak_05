import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/utils/number_formatter.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_cubit.dart';
import 'package:super_app/features/social/presentation/pages/create_post_page.dart';
import 'package:super_app/features/social/presentation/widgets/post_card.dart';

class PostActionBar extends StatelessWidget {
  final PostEntity post;
  final WherePost? wherePost;

  const PostActionBar({super.key, required this.post, this.wherePost = WherePost.feed});

  @override
  Widget build(BuildContext context) {
    final bool isThread = wherePost == WherePost.thread;

    // Thread görünümünde sadece Like/Dislike sağa yaslı
    if (isThread) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildLikeButton(context, compact: true),
          const SizedBox(width: 16),
          _buildDislikeButton(context, compact: true),
        ],
      );
    }

    // Normal Görünüm (Feed veya View)
    return Padding(
      // View modunda soldan biraz boşluk bırakabiliriz
      padding: wherePost == WherePost.view ? const EdgeInsets.only(left: 48.0) : EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: wherePost == WherePost.view ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
        children: [
          _buildExpandedAction(
            child: _AnimatedActionButton(
              icon: AppIcons.replyOutline,
              activeIcon: AppIcons.replyActive,
              count: post.stats.repliesCount,
              isActive: false,
              onTap: () {}, // Reply action
            ),
          ),
          _buildExpandedAction(
            child: _AnimatedActionButton(
              icon: AppIcons.repost,
              activeIcon: AppIcons.repost,
              count: post.stats.repostsCount,
              isActive: post.isReposted,
              activeColor: AppColors.primary,
              onTap: () => _showRepostOptions(context, post.id),
            ),
          ),
          _buildExpandedAction(child: _buildLikeButton(context)),
          _buildExpandedAction(child: _buildDislikeButton(context)),
        ],
      ),
    );
  }

  Widget _buildExpandedAction({required Widget child}) {
    return Expanded(child: child);
  }

  Widget _buildLikeButton(BuildContext context, {bool compact = false}) {
    return _AnimatedActionButton(
      icon: AppIcons.likeOutline,
      activeIcon: AppIcons.likeActive,
      count: post.stats.likesCount,
      isActive: post.myVote == 'like',
      activeColor: const Color(0xFF00C853),
      shouldBounce: true,
      useFlexible: !compact,
      onTap: () => context.read<PostItemCubit>().toggleVote('like'),
    );
  }

  Widget _buildDislikeButton(BuildContext context, {bool compact = false}) {
    return _AnimatedActionButton(
      icon: AppIcons.dislikeOutline,
      activeIcon: AppIcons.dislikeActive,
      count: post.stats.dislikesCount,
      isActive: post.myVote == 'dislike',
      activeColor: const Color(0xFFD32F2F),
      shouldBounce: true,
      useFlexible: !compact,
      onTap: () => context.read<PostItemCubit>().toggleVote('dislike'),
    );
  }

  void _showRepostOptions(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext bottomSheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              // TODO isReposted ? Profilinden kaldır : Bunu doğrudan profilinde paylaş
              // 1. SEÇENEK: TEKRARLA (Saf Repost)
              ListTile(
                leading: const Icon(AppIcons.repost, size: 24),
                title: Text(post.isReposted ? 'Tekrarı sil' : 'Tekrarla', style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
                subtitle: Text('Bunu doğrudan profilinde paylaş', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.subtitleGrey)),
                onTap: () {
                  Navigator.pop(bottomSheetContext);

                  context.read<PostItemCubit>().toggleRepost();
                },
              ),
              const Divider(),
              // 2. SEÇENEK: ALINTI YAP (Quote)
              ListTile(
                leading: const Icon(AppIcons.quote, size: 24),
                title: Text('Alıntı Yap', style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
                subtitle: Text('Yorumunu ekleyerek paylaş', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.subtitleGrey)),
                onTap: () {
                  Navigator.pop(bottomSheetContext); // BottomSheet'i kapat

                  // CreatePostPage'e alıntılanan postu gönderiyoruz
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreatePostPage(quotedPost: post),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showQuoteDialog(BuildContext context, String postId) {
    final TextEditingController quoteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Alıntı Yap"),
          content: TextField(
            controller: quoteController,
            decoration: const InputDecoration(hintText: "Düşüncelerin neler?", border: OutlineInputBorder()),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("İptal")),
            ElevatedButton(
              onPressed: () {
                if (quoteController.text.isNotEmpty) {
                  // Alıntı işlemi bir "yeni post oluşturma" işlemidir.
                  // PostActorBloc veya CreatePostCubit kullanılabilir.
                  // TODO QUOTE
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text("Gönder"),
            ),
          ],
        );
      },
    );
  }
}

class _AnimatedActionButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final Color color;
  final Color activeColor;
  final bool isActive;
  final int count;
  final VoidCallback? onTap;
  final bool shouldBounce;
  final bool useFlexible;

  const _AnimatedActionButton({
    required this.icon,
    required this.activeIcon,
    this.color = AppColors.subtitleGrey,
    this.activeColor = AppColors.primary,
    required this.isActive,
    required this.count,
    this.onTap,
    this.shouldBounce = false,
    this.useFlexible = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcon(),
            const SizedBox(width: 6),
            _buildLabel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    // Animasyon basitleştirildi. Eğer çok kompleks bir bounce isteniyorsa
    // Stateful widget korunabilir, ancak genelde AnimatedSwitcher yeterlidir.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: Icon(
        isActive ? activeIcon : icon,
        key: ValueKey<bool>(isActive),
        size: 20,
        color: isActive ? activeColor : color,
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    Widget text = Text(
      NumberFormatter.compact(count),
      style: TextStyle(
        color: isActive ? activeColor : color,
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (useFlexible) {
      return Flexible(child: text);
    }
    return text;
  }
}