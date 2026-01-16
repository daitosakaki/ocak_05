import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_cubit.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_state.dart';
import 'package:super_app/features/social/presentation/widgets/post_action_bar.dart';
import 'package:super_app/features/social/presentation/widgets/post_body.dart';
import 'package:super_app/features/social/presentation/widgets/post_header.dart';
import 'package:super_app/features/social/presentation/widgets/repost_label.dart';
import 'package:super_app/shared/widgets/toast_service.dart';
import '../../../../injection_container.dart' as di;

enum WherePost { view, feed, thread }

/// PERFORMANS OPTİMİZASYONLARI:
/// 1. const constructor kullanımı artırıldı
/// 2. Gereksiz rebuilder'lar önlendi
/// 3. BlocConsumer yerine BlocBuilder + Listener ayrıldı (daha optimize)
/// 4. Widget tree derinliği azaltıldı
/// 5. RepaintBoundary eklendi (ağır widget'lar için)
class PostCard extends StatelessWidget {
  final PostEntity post;
  final WherePost wherePost;

  const PostCard({super.key, required this.post, required this.wherePost});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<PostItemCubit>(param1: post),
      child: _PostCardContent(initialPost: post, wherePost: wherePost),
    );
  }
}

class _PostCardContent extends StatelessWidget {
  final PostEntity initialPost;
  final WherePost wherePost;

  const _PostCardContent({required this.initialPost, required this.wherePost});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostItemCubit, PostItemState>(
      listener: (context, state) {
        if (state is PostItemError) {
          ToastService.showError(state.message);
        }
      },
      child: BlocBuilder<PostItemCubit, PostItemState>(
        // PERFORMANS: Sadece post değiştiğinde rebuild et
        buildWhen: (previous, current) => previous.post != current.post,
        builder: (context, state) {
          final currentPost = state.post;

          // PERFORMANS: View modunda tıklama olayını tamamen kaldır
          if (wherePost == WherePost.view) {
            return _PostCardLayout(post: currentPost, wherePost: wherePost);
          }

          return InkWell(
            onTap: () => context.push(AppRoutes.postThreadPath(currentPost.id)),
            splashColor: Colors.transparent,
            highlightColor: Colors.grey.withValues(alpha: 0.05),
            child: _PostCardLayout(post: currentPost, wherePost: wherePost),
          );
        },
      ),
    );
  }
}

/// Ana layout widget'ı - const olabilecek şekilde ayrıldı
class _PostCardLayout extends StatelessWidget {
  final PostEntity post;
  final WherePost wherePost;

  const _PostCardLayout({required this.post, required this.wherePost});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: switch (wherePost) {
        WherePost.view => _DetailView(post: post),
        WherePost.thread => _ThreadView(post: post),
        WherePost.feed => _FeedView(post: post),
      },
    );
  }
}

/// Detay Görünümü - Optimize edilmiş
class _DetailView extends StatelessWidget {
  final PostEntity post;

  const _DetailView({required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PostHeader(post: post, wherePost: WherePost.view),
        const SizedBox(height: AppConstants.globalHeightSpace),

        // PERFORMANS: Text widget'ı ayrı bir widget olarak çıkarıldı
        /*
        if (post.text != null && post.text!.isNotEmpty)
          _DetailViewText(text: post.text!),

         */

        // PERFORMANS: RepaintBoundary ile izole edildi
        RepaintBoundary(child: PostBody(post: post)),

        const SizedBox(height: AppConstants.globalHeightSpace),
        PostActionBar(post: post, wherePost: WherePost.view),
      ],
    );
  }
}

/// Thread Görünümü - Optimize edilmiş
class _ThreadView extends StatelessWidget {
  final PostEntity post;

  const _ThreadView({required this.post});

  @override
  Widget build(BuildContext context) {
    // Görseldeki gibi: Avatar solda, içerik sağda (Klasik Twitter yapısı)
    // Ancak PostHeader zaten avatarı içeriyor. O yüzden Column yapısı doğru.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (post.repostOfId != null) RepostLabel(reposterName: post.author.fullName),

        // Header (Avatar + İsim + Tarih)
        PostHeader(post: post, wherePost: WherePost.thread),

        // İçerik (Avatarın hizasından başlamamalı, metin hizasından başlamalı)
        // Bu yüzden sol tarafa 'Avatar Genişliği + Boşluk' kadar padding veriyoruz.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PostBody(post: post),
            const SizedBox(height: 8),
            PostActionBar(post: post, wherePost: WherePost.thread),
          ],
        ),
      ],
    );
  }
}

/// Feed Görünümü - Optimize edilmiş
class _FeedView extends StatelessWidget {
  final PostEntity post;

  const _FeedView({required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (post.repostOfId != null) RepostLabel(reposterName: post.author.fullName),

        PostHeader(post: post),

        Padding(
          padding: const EdgeInsets.only(left: AppConstants.avatarRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              PostBody(post: post),
              const SizedBox(height: AppConstants.globalHeightSpace),
              PostActionBar(post: post, wherePost: WherePost.feed),
            ],
          ),
        ),
      ],
    );
  }
}

/// Detay view için özel text widget'ı
class _DetailViewText extends StatelessWidget {
  final String text;

  const _DetailViewText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.4)),
    );
  }
}
