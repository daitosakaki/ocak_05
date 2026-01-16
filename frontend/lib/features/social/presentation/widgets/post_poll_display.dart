import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/utils/date_utils.dart';
import 'package:super_app/features/social/domain/entities/attachment_entity.dart';

class PostPollDisplay extends StatelessWidget {
  final AttachmentEntity poll;
  final Function(String optionId) onVote;

  const PostPollDisplay({super.key, required this.poll, required this.onVote});

  @override
  Widget build(BuildContext context) {
    final options = poll.pollOptions ?? [];

    final int totalVotes = poll.pollTotalVotes ?? options.fold(0, (sum, item) => sum + (item.voteCount ?? 0));

    final bool hasVoted = poll.votedOptionId != null;

    final bool isExpired = poll.pollEndsAt != null && DateTime.now().isAfter(poll.pollEndsAt!);

    final bool showResults = hasVoted || isExpired;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (poll.pollQuestion != null && poll.pollQuestion!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(poll.pollQuestion!, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
          ),

        ...options.map((option) {
          final isSelected = option.id == poll.votedOptionId;
          final int voteCount = option.voteCount ?? 0;

          final double percentage = totalVotes == 0 ? 0 : (voteCount / totalVotes);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: showResults ? _buildResultBar(option.text, percentage, isSelected) : _buildVoteButton(option.text, () => onVote(option.id)),
          );
        }),

        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Text("$totalVotes oy", style: TextStyle(color: AppColors.subtitleGrey, fontSize: 13)),
              const SizedBox(width: 8),
              const Text("•", style: TextStyle(color: AppColors.subtitleGrey)),
              const SizedBox(width: 8),
              Text(
                DateUtilsHelper.getRemainingTime(poll.pollEndsAt),
                style: TextStyle(
                  // Süre bittiyse kırmızı veya belirgin, devam ediyorsa gri
                  color: isExpired ? Colors.red : AppColors.subtitleGrey,
                  fontSize: 13,
                  fontWeight: isExpired ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ... _buildVoteButton ve _buildResultBar metodları aynı kalacak ...
  Widget _buildVoteButton(String text, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(double.infinity, 40),
        ),
        child: Text(
          text,
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildResultBar(String text, double percentage, bool isSelected) {
    return Stack(
      children: [
        Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              height: 40,
              width: constraints.maxWidth * percentage,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
            );
          },
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  text,
                  style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: Colors.black87),
                ),
                Text(
                  "${(percentage * 100).toStringAsFixed(1)}%",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
