import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_cubit.dart';
import 'package:super_app/features/social/presentation/bloc/post_item/post_item_state.dart';
import 'package:super_app/features/social/presentation/widgets/post_action_bar.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/injection_container.dart';

// İlgili Bloc ve Event/State importları
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_state.dart';

// Yorum listesindeki elemanlar için (veya istenirse detay için de kullanılabilir)
import 'package:super_app/features/social/presentation/widgets/post_card.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

class PostDetailPage extends StatelessWidget {
  final String postId;

  const PostDetailPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PostDetailBloc>()..add(LoadPostDetailEvent(postId: postId)),
      child: const _PostDetailView(),
    );
  }
}

class _PostDetailView extends StatefulWidget {
  const _PostDetailView();

  @override
  State<_PostDetailView> createState() => _PostDetailViewState();
}

class _PostDetailViewState extends State<_PostDetailView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<PostDetailBloc>().add(const LoadMoreRepliesEvent());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.strings.post.detail), // "Gönderi" veya "Mesajı Görüntüle"
          centerTitle: false,
          elevation: 0,
          actions: [
            // view.dart'tan alınan PopupMenu yapısı
            PopupMenuButton(
              icon: const Icon(Icons.more_horiz),
              // AppIcons.moveUser yerine standart ikon
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
              itemBuilder: (BuildContext context) => [
                PopupMenuItem(
                  value: 0,
                  child: Row(
                    children: [
                      Icon(AppIcons.share, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      const Text("Share"), // t.strings.post.sharePost
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 1,
                  child: Row(
                    children: const [
                      Icon(Icons.report_problem, color: AppColors.subtitleGrey),
                      SizedBox(width: 8),
                      Text("Report user"), // t.strings.user.report
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                // TODO: Aksiyonları işle
              },
            ),
          ],
        ),
        body: BlocBuilder<PostDetailBloc, PostDetailState>(
          builder: (context, state) {
            // 1. Yükleniyor
            if (state.status == PostDetailStatus.loading) {
              return AppIndicator();
            }

            // 2. Hata
            if (state.status == PostDetailStatus.failure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.errorMessage ?? t.strings.general.error),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (state.post != null) {
                          context.read<PostDetailBloc>().add(LoadPostDetailEvent(postId: state.post!.id));
                        }
                      },
                      child: Text(t.strings.general.retry),
                    ),
                  ],
                ),
              );
            }

            // 3. Veri Yoksa
            if (state.post == null) return const SizedBox.shrink();

            final post = state.post!;

            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<PostDetailBloc>().add(LoadPostDetailEvent(postId: post.id));
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      // 1 Ana post + 1 Divider/Header + Yorumlar + Loader
                      itemCount: 1 + state.replies.length + (state.hasReachedMaxReplies ? 0 : 1),
                      itemBuilder: (context, index) {
                        // A. ANA POST DETAYI (view.dart tasarımı)
                        if (index == 0) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMainPostDetail(context, post),
                              const Divider(thickness: 1, height: 1),
                              // Yorumlar Başlığı (Opsiyonel)
                              if (state.replies.isNotEmpty) const SizedBox(height: 8),
                            ],
                          );
                        }

                        // B. YORUM LISTESI
                        final replyIndex = index - 1;

                        // Loader
                        if (replyIndex >= state.replies.length) {
                          return const Padding(padding: EdgeInsets.all(16.0), child: AppIndicator());
                        }

                        // Yorum Kartı
                        final reply = state.replies[replyIndex];
                        return Column(
                          children: [
                            PostCard(post: reply, wherePost: WherePost.feed),
                            // Yorumlar standart kart olabilir
                            const Divider(height: 1),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // 4. ALT INPUT ALANI
                _buildReplyInput(context),
              ],
            );
          },
        ),
      ),
    );
  }

  /// view.dart yapısına uygun Ana Post Detayı
  Widget _buildMainPostDetail(BuildContext context, PostEntity post) {
    return BlocProvider(
      create: (context) => sl<PostItemCubit>(param1: post),
      child: BlocBuilder<PostItemCubit, PostItemState>(
        builder: (context, state) {
          // Cubit'teki güncel post verisini kullanıyoruz (Örn: Like atınca sayı artsın diye)
          final currentPost = state.post;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Üst Kısım: Avatar, İsim, Username
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Row(
                  children: [
                    UserAvatar(user: post.author),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  post.author.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              // Verified Icon (varsa)
                              const SizedBox(width: 4),
                              if (post.author.isVerified) Icon(AppIcons.verified, size: 16, color: post.author.isPremium ? AppColors.primary : AppColors.verified),
                            ],
                          ),
                          Text("@${post.author.username}", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.subtitleGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.globalHeightSpace),

              // 2. Post Metni (Daha büyük font)
              if (post.text != null)
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(post.text!, style: Theme.of(context).textTheme.bodyLarge),
                ),

              // 3. Medya (Fotoğraf vb. varsa buraya eklenir)
              /* if (post.images.isNotEmpty) ... */
              const SizedBox(height: 4),

              /*
              // 4. Tarih (Ortalanmış)
              Padding(
                padding: const EdgeInsets.all(AppConstants.globalPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(DateFormat('HH:mm:ss - dd MMMM yyyy').format(post.createdAt), style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey)),
                        Text('@${post.author.username}', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.globalHeightSpace),

               */

              const Divider(),
              const SizedBox(height: AppConstants.globalHeightSpace),

              // 5. Aksiyon Butonları (Yayılmış)
              PostActionBar(post: currentPost, wherePost: WherePost.view),
              const SizedBox(height: AppConstants.globalHeightSpace),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReplyInput(BuildContext context) {
    final TextEditingController textController = TextEditingController();

    return BlocConsumer<PostDetailBloc, PostDetailState>(
      listenWhen: (previous, current) => previous.replyStatus != current.replyStatus,
      listener: (context, state) {
        if (state.replyStatus == ReplyStatus.success) {
          textController.clear();
          FocusScope.of(context).unfocus();
          ToastService.showSuccess("Reply sent");
        }
        if (state.replyStatus == ReplyStatus.failure) {
          ToastService.showWarning("Reply could not be sent");
        }
      },
      builder: (context, state) {
        final isSending = state.replyStatus == ReplyStatus.sending;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: textController,
              enabled: !isSending,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "Write your answer...",
                hintStyle: TextStyle(color: AppColors.subtitleGrey),
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.1),
                suffixIcon: IconButton(
                  icon: isSending ? const AppIndicator() : Icon(AppIcons.send, color: AppColors.primary),
                  onPressed: isSending
                      ? null
                      : () {
                          if (textController.text.trim().isNotEmpty) {
                            context.read<PostDetailBloc>().add(SendReplyEvent(textController.text));
                          }
                        },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
