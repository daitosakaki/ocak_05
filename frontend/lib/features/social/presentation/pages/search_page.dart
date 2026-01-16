import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/utils/number_formatter.dart';
import 'package:super_app/features/social/domain/entities/trending_topic_entity.dart';
import 'package:super_app/features/social/presentation/bloc/search/search_bloc.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/injection_container.dart';

// PostCard widget'ı importu
import 'package:super_app/features/social/presentation/widgets/post_card.dart';

// PostEntity importu (SearchResultsPage için)
import 'package:super_app/features/social/domain/entities/post_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Sayfa açıldığında trendleri yükle
      create: (context) => sl<SearchBloc>()..add(SearchLoadTrending()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, centerTitle: true, forceMaterialTransparency: true, title: _buildSearchField(context)),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          // 1. Arama kutusu doluysa -> Sonuçları göster
          if (state.query.isNotEmpty) {
            if (state.status == SearchStatus.loading) {
              return AppIndicator();
            }
            if (state.status == SearchStatus.failure) {
              return Center(child: Text(state.errorMessage ?? "Hata"));
            }
            if (state.users.isEmpty) {
              return const Center(child: Text("Kullanıcı bulunamadı."));
            }
            return _buildUserList(state.users);
          }

          // 2. Arama kutusu boşsa -> Trend Topicleri Göster (Varsayılan)
          return _buildTrendTopics(state.trendingTopics);
        },
      ),
    );
  }

  /// Arama Kutusu
  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: TextField(
        controller: _controller,
        autofocus: false,
        decoration: InputDecoration(
          hintText: 'SuperApp\'te Ara',
          //border: InputBorder.none,
          prefixIcon: const Icon(AppIcons.search, color: Colors.grey),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(AppIcons.clear, color: Colors.grey, size: 20),
                  onPressed: () {
                    _controller.clear();
                    setState(() {});

                    context.read<SearchBloc>().add(SearchCleared());
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        onChanged: (query) {
          setState(() {});

          context.read<SearchBloc>().add(SearchQueryChanged(query));
        },
      ),
    );
  }

  /// Kullanıcı Sonuç Listesi (Mevcut kodun)
  Widget _buildUserList(List<UserEntity> users) {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
            child: user.profileImage == null ? const Icon(AppIcons.user) : null,
          ),
          title: Text(user.fullName),
          subtitle: Text('@${user.username}'),
          onTap: () {
            // Profil sayfasına git
            context.push('/user/${user.id}');
          },
        );
      },
    );
  }

  /// Trend Topic Listesi
  Widget _buildTrendTopics(List<TrendingTopicEntity> trends) {
    if (trends.isEmpty) {
      return const Center(child: Text("Henüz trend veri yok"));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: trends.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final trend = trends[index];

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          title: Text("${index + 1} · Gündem", style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                trend.tag, // trend.tag
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text("${NumberFormatter.compact(trend.count)} Post", style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          //trailing: const Icon(AppIcons.menu),
          onTap: () {
            context.push('/search-results?q=${Uri.encodeComponent(trend.tag)}');
          },
        );
      },
    );
  }
}

/// 4. YENİ SAYFA: Sonuçları Listeleyen Sayfa
class SearchResultsPage extends StatefulWidget {
  final String query;

  const SearchResultsPage({super.key, required this.query});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late Future<List<PostEntity>> _searchFuture;

  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında aramayı başlat
    _searchFuture = sl<PostRepository>().searchPosts(query: widget.query, page: 1, limit: 20);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.query),
        // Başlık seçilen hashtag olur
        centerTitle: true,
      ),
      body: FutureBuilder<List<PostEntity>>(
        future: _searchFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return AppIndicator();
          }
          if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Bu konuyla ilgili gönderi bulunamadı."));
          }

          final posts = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: posts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              return PostCard(post: posts[index], wherePost: WherePost.feed);
            },
          );
        },
      ),
    );
  }
}
