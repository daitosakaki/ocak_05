// lib/features/social/presentation/pages/create_post/widgets/create_post_text_field.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';
import 'package:super_app/shared/widgets/social_text_editing_controller.dart';

class CreatePostTextField extends StatelessWidget {
  final SocialTextEditingController controller;
  final FocusNode focusNode;

  const CreatePostTextField({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: null,
        minLines: 3,
        maxLength: 500,
        textInputAction: TextInputAction.newline,
        decoration: InputDecoration(
          focusedBorder: InputBorder.none,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.all(12),
          disabledBorder: InputBorder.none,
          filled: true,
          counterText: '',
          hintText: t.strings.post.what_would_you_like_to_share,
        ),
          onChanged: (value) {
            context.read<CreatePostCubit>().updateContent(value);
          }
      ),
    );
  }
}