import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/utils/thread_flattener.dart';
import 'package:super_app/features/social/presentation/widgets/post_card.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:super_app/features/social/presentation/bloc/post_detail/post_detail_state.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/toast_service.dart';
import '../../../../core/constants/app_icons.dart';

const double _indentWidth = 16.0;
const double _topOffset = 12.0;
const double _lineWidth = 1;

class PostThreadPage extends StatefulWidget {
  final String postId;

  const PostThreadPage({super.key, required this.postId});

  @override
  State<PostThreadPage> createState() => _PostThreadPageState();
}

class _PostThreadPageState extends State<PostThreadPage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _replyController = TextEditingController();
  final FocusNode _replyFocusNode = FocusNode();
  late AnimationController _fabAnimationController;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 500 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
      _fabAnimationController.forward();
    } else if (_scrollController.offset <= 500 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
      _fabAnimationController.reverse();
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _replyController.dispose();
    _replyFocusNode.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (context) => sl<PostDetailBloc>()..add(GetPostThreadEvent(widget.postId)),
      child: BlocListener<PostDetailBloc, PostDetailState>(
        listenWhen: (previous, current) => previous.replyStatus != current.replyStatus,
        listener: (context, state) {
          if (state.replyStatus == ReplyStatus.success) {
            _replyController.clear();
            FocusScope.of(context).unfocus();
            ToastService.showSuccess("Reply sent");
            context.read<PostDetailBloc>().add(GetPostThreadEvent(widget.postId));
          } else if (state.replyStatus == ReplyStatus.failure) {
            ToastService.showWarning(state.replyErrorMessage ?? "Reply could not be sent");
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Thread', style: TextStyle(fontWeight: FontWeight.w600)),
            elevation: 0,
            scrolledUnderElevation: 1,
            surfaceTintColor: colorScheme.surfaceTint,
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: _buildThreadList()),
                  _buildReplyInput(context),
                ],
              ),
              _buildScrollToTopButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollToTopButton() {
    return Positioned(
      right: 16,
      bottom: 88,
      child: ScaleTransition(
        scale: CurvedAnimation(
          parent: _fabAnimationController,
          curve: Curves.easeOutBack,
        ),
        child: FloatingActionButton.small(
          onPressed: _scrollToTop,
          elevation: 4,
          child: const Icon(Icons.arrow_upward_rounded, size: 20),
        ),
      ),
    );
  }

  Widget _buildThreadList() {
    return BlocBuilder<PostDetailBloc, PostDetailState>(
      builder: (context, state) {
        if (state is PostDetailLoading) {
          return const Center(child: AppIndicator());
        }

        if (state is PostThreadLoaded) {
          final rawComments = ThreadFlattener.flatten(state.threadTree);

          if (rawComments.isEmpty) {
            return _buildEmptyState();
          }

          List<_UiThreadItem> flatComments = rawComments.map((item) {
            return _UiThreadItem(post: item.post, depth: item.depth);
          }).toList();

          int targetIndex = flatComments.indexWhere((item) => item.post.id == widget.postId);
          if (targetIndex == -1 && flatComments.isNotEmpty) targetIndex = 0;

          for (int i = 0; i < flatComments.length; i++) {
            if (i < targetIndex) {
              flatComments[i].depth = i;
            } else if (i == targetIndex) {
              flatComments[i].depth = targetIndex;
            } else {
              int originalDepth = rawComments[i].depth;
              int targetOriginalDepth = rawComments[targetIndex].depth;
              flatComments[i].depth = originalDepth - targetOriginalDepth - 1;
            }
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<PostDetailBloc>().add(GetPostThreadEvent(widget.postId));
            },
            edgeOffset: 0,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final item = flatComments[index];
                        final isTarget = index == targetIndex;
                        final activeLevels = _calculateActiveLevels(flatComments, index);

                        bool hasChild = false;
                        if (index + 1 < flatComments.length) {
                          if (flatComments[index + 1].depth > item.depth) {
                            hasChild = true;
                          }
                        }

                        return _ThreadItemCard(
                          item: item,
                          isTarget: isTarget,
                          activeLevels: activeLevels,
                          hasChild: hasChild,
                          index: index,
                        );
                      },
                      childCount: flatComments.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is PostDetailError) {
          return _buildErrorState(state.message);
        }

        return _buildEmptyState();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.forum_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No comments yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to reply',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              context.read<PostDetailBloc>().add(GetPostThreadEvent(widget.postId));
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyInput(BuildContext context) {

    return BlocSelector<PostDetailBloc, PostDetailState, ReplyStatus>(
      selector: (state) => state.replyStatus,
      builder: (context, replyStatus) {
        final isSending = replyStatus == ReplyStatus.sending;

        return SafeArea(
          top: false,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _replyController,
            builder: (context, value, child) {
              final isTextEmpty = value.text.trim().isEmpty;

              return Padding(
                padding: const EdgeInsets.all(4.0),
                child: TextField(
                  controller: _replyController,
                  focusNode: _replyFocusNode,
                  enabled: !isSending,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 1,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Write a reply...",
                    hintStyle: TextStyle(color: AppColors.subtitleGrey),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    suffixIcon: isSending
                        ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(width: 20, height: 20, child: AppIndicator()),
                    )
                        : IconButton(
                      icon: Icon(
                        AppIcons.send,
                        color: isTextEmpty ? AppColors.subtitleGrey : AppColors.primary,
                      ),
                      onPressed: isTextEmpty
                          ? null
                          : () {
                        final text = value.text.trim();
                        if (text.isNotEmpty) {
                          context.read<PostDetailBloc>().add(SendReplyEvent(text));
                        }
                      },
                    ),
                  ),
                  onSubmitted: (isSending || isTextEmpty)
                      ? null
                      : (text) {
                    final trimmedText = text.trim();
                    if (trimmedText.isNotEmpty) {
                      context.read<PostDetailBloc>().add(SendReplyEvent(trimmedText));
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _sendReply(BuildContext context) {
    final text = _replyController.text.trim();
    if (text.isNotEmpty) {
      context.read<PostDetailBloc>().add(SendReplyEvent(text));
    }
  }

  Set<int> _calculateActiveLevels(List<_UiThreadItem> list, int currentIndex) {
    final currentDepth = list[currentIndex].depth;
    final Set<int> activeLevels = {};
    for (int level = 1; level < currentDepth; level++) {
      bool continuesBelow = false;
      for (int i = currentIndex + 1; i < list.length; i++) {
        if (list[i].depth >= level) {
          if (list[i].depth == level) {
            continuesBelow = true;
            break;
          }
        } else {
          break;
        }
      }
      if (continuesBelow) activeLevels.add(level);
    }
    bool iHaveSiblingBelow = false;
    for (int i = currentIndex + 1; i < list.length; i++) {
      if (list[i].depth == currentDepth) {
        iHaveSiblingBelow = true;
        break;
      }
      if (list[i].depth < currentDepth) break;
    }
    if (iHaveSiblingBelow) activeLevels.add(currentDepth);
    return activeLevels;
  }
}

class _ThreadItemCard extends StatefulWidget {
  final _UiThreadItem item;
  final bool isTarget;
  final Set<int> activeLevels;
  final bool hasChild;
  final int index;

  const _ThreadItemCard({
    required this.item,
    required this.isTarget,
    required this.activeLevels,
    required this.hasChild,
    required this.index,
  });

  @override
  State<_ThreadItemCard> createState() => _ThreadItemCardState();
}

class _ThreadItemCardState extends State<_ThreadItemCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 300 + (widget.index * 30).clamp(0, 200)),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isTarget)
                CustomPaint(
                  size: Size((widget.item.depth * _indentWidth).toDouble(), double.infinity),
                  painter: _ModernThreadLinePainter(
                    depth: widget.item.depth,
                    activeLevels: widget.activeLevels,
                    hasChild: widget.hasChild,
                    indentWidth: _indentWidth,
                    topOffset: _topOffset,
                    color: AppColors.subtitleGrey,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (widget.isTarget)
                      Divider(),
                    PostCard(
                      post: widget.item.post,
                      wherePost: widget.isTarget ? WherePost.view : WherePost.thread,
                    ),
                    if (widget.isTarget)
                      Divider(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UiThreadItem {
  final dynamic post;
  int depth;
  _UiThreadItem({required this.post, required this.depth});
}

class _ModernThreadLinePainter extends CustomPainter {
  final int depth;
  final Set<int> activeLevels;
  final bool hasChild;
  final double indentWidth;
  final double topOffset;
  final Color color;

  _ModernThreadLinePainter({
    required this.depth,
    required this.activeLevels,
    required this.hasChild,
    required this.indentWidth,
    required this.topOffset,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _lineWidth
      ..strokeCap = StrokeCap.round;

    for (int level in activeLevels) {
      final double x = (level * indentWidth) - (indentWidth / 2);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    if (depth > 0) {
      final double myX = (depth * indentWidth) - (indentWidth / 2);
      final path = Path();
      path.moveTo(myX, 0);
      path.lineTo(myX, topOffset);
      path.quadraticBezierTo(
        myX,
        topOffset + 4,
        myX + 4,
        topOffset + 4,
      );
      path.lineTo(myX + (indentWidth / 2), topOffset + 4);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ModernThreadLinePainter oldDelegate) =>
      depth != oldDelegate.depth ||
          activeLevels != oldDelegate.activeLevels ||
          hasChild != oldDelegate.hasChild;
}