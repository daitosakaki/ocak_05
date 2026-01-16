// lib/features/social/presentation/pages/create_post/widgets/poll_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/utils/date_utils.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';
import 'package:super_app/features/social/presentation/widgets/create_page/duration_dropdowns.dart';

class PollSection extends StatelessWidget {
  final CreatePostState state;

  const PollSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CreatePostCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PollQuestionField(onChanged: cubit.updatePollQuestion),
        const SizedBox(height: 12),
        ..._buildPollOptions(context, cubit),
        if (state.pollOptions.length < 4)
          TextButton.icon(
            onPressed: cubit.addPollOption,
            icon: const Icon(AppIcons.add),
            label: const Text("Seçenek Ekle"),
          ),
        const Divider(height: 24),
        _DurationSection(state: state, cubit: cubit),
        _RemovePollButton(onPressed: cubit.togglePoll),
      ],
    );
  }

  List<Widget> _buildPollOptions(BuildContext context, CreatePostCubit cubit) {
    return List.generate(state.pollOptions.length, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _PollOptionField(
          index: index,
          canRemove: state.pollOptions.length > 2,
          onChanged: (val) => cubit.updatePollOption(index, val),
          onRemove: () => cubit.removePollOption(index),
        ),
      );
    });
  }
}

class _PollQuestionField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _PollQuestionField({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: t.strings.post.poll.question_hint,
      ),
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }
}

class _PollOptionField extends StatelessWidget {
  final int index;
  final bool canRemove;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  const _PollOptionField({
    required this.index,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: "${index + 1}. Seçenek",
              prefixIcon: const Icon(
                Icons.radio_button_unchecked,
                size: 20,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
        if (canRemove)
          IconButton(
            icon: Icon(AppIcons.close, color: AppColors.subtitleGrey),
            onPressed: onRemove,
          ),
      ],
    );
  }
}

class _DurationSection extends StatelessWidget {
  final CreatePostState state;
  final CreatePostCubit cubit;

  const _DurationSection({
    required this.state,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.strings.post.poll.duration,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DurationValueDropdown(
                value: state.durationValue,
                unit: state.durationUnit,
                onChanged: cubit.setDurationValue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: DurationUnitDropdown(
                value: state.durationUnit,
                onChanged: cubit.setDurationUnit,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            "${t.strings.post.poll.poll_duration}: ${DateUtilsHelper.formatDuration(state.totalMinutes)}",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _RemovePollButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _RemovePollButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          t.strings.post.poll.remove_poll,
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}