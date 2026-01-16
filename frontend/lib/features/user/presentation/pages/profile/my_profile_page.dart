import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_constants.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_event.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_bloc.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_event.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_state.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // userId: null -> Kendi profilim
      create: (context) =>
          sl<ProfileBloc>()..add(const LoadProfileEvent(userId: null)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.strings.navigation.profile),
          actions: [
            // Ayarlar
            IconButton(
              icon: const Icon(AppIcons.settings),
              onPressed: () async {
                // 1. Düzenleme sayfasına git ve dönmesini bekle
                await context.push(AppRoutes.editProfile);

                // 2. Sayfa kapandığında (geri gelindiğinde) verileri yenile
                if (context.mounted) {
                  context.read<ProfileBloc>().add(
                    const LoadProfileEvent(userId: null),
                  );
                }
              },
            ),
            /*
            // Çıkış Yap
            IconButton(
              icon: const Icon(AppIcons.logout),
              onPressed: () {
                _showLogoutDialog(context);
              },
            ),

             */
          ],
        ),
        body: const _MyProfileView(),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Çıkış Yap"),
        content: const Text("Hesabından çıkış yapmak istediğine emin misin?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("İptal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
            child: const Text("Çıkış", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _MyProfileView extends StatelessWidget {
  const _MyProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.status == ProfileStatus.loading) {
          return AppIndicator();
        }

        if (state.status == ProfileStatus.failure) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.errorMessage ?? t.strings.general.error),
                ElevatedButton(
                  onPressed: () => context.read<ProfileBloc>().add(
                    const LoadProfileEvent(userId: null),
                  ),
                  child: Text(t.strings.general.retry),
                ),
              ],
            ),
          );
        }

        final user = state.user;
        if (user == null) return const SizedBox.shrink();

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Header (Avatar, İsim, Bio)
            SliverToBoxAdapter(child: _buildProfileHeader(context, user)),

            // 2. İstatistikler
            SliverToBoxAdapter(child: _buildStatsRow(context,user)),

            // 3. Profili Düzenle Butonu
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12,
                ),
                child: OutlinedButton(
                  onPressed: () => context.push(
                    '/${AppRoutes.profile}/${AppRoutes.editProfile}',
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("Profili Düzenle"),
                ),
              ),
            ),

            // 4. Tab Bar (SliverPersistentHeader ile yapılabilir) veya Basit Başlık
             SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Gönderiler",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // 5. Gönderi Listesi (Grid veya List)
            // Not: Burada kullanıcının postlarını çeken ayrı bir Bloc veya Logic olmalı.
            // Şimdilik placeholder Grid gösteriyoruz.
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  childAspectRatio: 1,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Icon(AppIcons.image, color: Colors.grey),
                    );
                  },
                  childCount: user.stats.postsCount > 0
                      ? user.stats.postsCount
                      : 0,
                ),
              ),
            ),

            // Alt boşluk
            const SliverToBoxAdapter(child: SizedBox(height: 50)),
          ],
        );
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserEntity user) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          UserAvatar(user: user, radius: AppConstants.profileAvatarRadius),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            style: Theme.of(
              context,
            ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            "@${user.username}",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
          ),
          if (user.bio != null && user.bio!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              user.bio!,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, UserEntity user) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(context,"Gönderi", user.stats.postsCount),
          _buildStatItem(context,"Takipçi", user.stats.followersCount),
          _buildStatItem(context,"Takip", user.stats.followingCount),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(          context,
        ).textTheme.labelMedium?.copyWith(color: Colors.grey)),
      ],
    );
  }
}
