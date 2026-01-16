import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/social/presentation/widgets/post_card.dart'; // PostCard widget'ınız
import 'package:super_app/features/user/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import 'package:super_app/injection_container.dart' as di;
import 'package:super_app/shared/widgets/app_indicator.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<BookmarksBloc>()..add(const LoadBookmarks()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.strings.user.bookmarks), // "Bookmarks"
        ),
        body: BlocBuilder<BookmarksBloc, BookmarksState>(
          builder: (context, state) {
            if (state.status == BookmarksStatus.loading) {
              return const Center(child: AppIndicator());
            } else if (state.status == BookmarksStatus.error) {
              return Center(child: Text(state.errorMessage));
            } else if (state.status == BookmarksStatus.loaded) {
              if (state.posts.isEmpty) {
                return Center(child: Text(t.strings.general.no_data));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.posts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final post = state.posts[index];
                  // PostCard widget'ı projenizde mevcut olmalı
                  return PostCard(post: post, wherePost: WherePost.feed);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
