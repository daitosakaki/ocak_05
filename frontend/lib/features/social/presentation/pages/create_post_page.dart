// lib/features/social/presentation/pages/create_post/create_post_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/bottom_toolbar.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/create_post_app_bar.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/create_post_text_field.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/media_grid.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/poll_section.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/quoted_post_preview.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/social_text_editing_controller.dart';
import 'package:super_app/shared/widgets/toast_service.dart';



class CreatePostPage extends StatelessWidget {
  final PostEntity? quotedPost;

  const CreatePostPage({super.key, this.quotedPost});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CreatePostCubit>(),
      child: _CreatePostView(quotedPost: quotedPost),
    );
  }
}

class _CreatePostView extends StatefulWidget {
  final PostEntity? quotedPost;
  const _CreatePostView({this.quotedPost});

  @override
  State<_CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<_CreatePostView> {
  late final SocialTextEditingController _textController;
  late final FocusNode _focusNode;
  PostEntity? _currentQuotedPost;

  @override
  void initState() {
    super.initState();
    _textController = SocialTextEditingController();
    _focusNode = FocusNode();
    _currentQuotedPost = widget.quotedPost;

    // ✅ TextField değişikliklerini Cubit'e bildir
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    context.read<CreatePostCubit>().updateContent(_textController.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handlePostCreation(BuildContext context) {
    context.read<CreatePostCubit>().createPost(
      quotedPostId: _currentQuotedPost?.id,
    );
  }

  void _removeQuotedPost() {
    setState(() => _currentQuotedPost = null);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreatePostCubit, CreatePostState>(
      listener: _handleStateChanges,
      builder: (context, state) {
        return Scaffold(
          appBar: CreatePostAppBar(
            isLoading: state.status == CreatePostStatus.loading,
            canPost: state.canPost, // ✅ State'ten canPost alınıyor
            onSend: () => _handlePostCreation(context),
          ),
          body: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: CreatePostTextField(
                        controller: _textController,
                        focusNode: _focusNode,
                      ),
                    ),
                    if (_currentQuotedPost != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: QuotedPostPreview(
                            post: _currentQuotedPost!,
                            onRemove: _removeQuotedPost,
                          ),
                        ),
                      ),
                    if (state.selectedFiles.isNotEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        sliver: MediaGrid(
                          files: state.selectedFiles,
                          mediaType: state.mediaType,
                        ),
                      ),
                    if (state.isPollActive)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: PollSection(state: state),
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  ],
                ),
              ),
              BottomToolbar(state: state),
            ],
          ),
        );
      },
    );
  }

  void _handleStateChanges(BuildContext context, CreatePostState state) {
    if (state.status == CreatePostStatus.success) {
      context.pop(true);
      ToastService.showSuccess(t.strings.post.the_post_has_been_shared);
    } else if (state.status == CreatePostStatus.failure) {
      ToastService.showError(
        state.errorMessage ?? t.strings.error.something_went_wrong,
      );
    }
  }
}