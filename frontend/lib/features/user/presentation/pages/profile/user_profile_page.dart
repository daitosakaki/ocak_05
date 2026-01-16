import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_bloc.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_event.dart';
import 'package:super_app/features/user/presentation/bloc/profile/profile_state.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/injection_container.dart' as di;
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

class UserProfilePage extends StatelessWidget {
  final String userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<ProfileBloc>()..add(LoadProfileEvent(userId: userId)),
      child: const _UserProfileView(),
    );
  }
}

class _UserProfileView extends StatelessWidget {
  const _UserProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<ProfileBloc, ProfileState>(
          buildWhen: (previous, current) => previous.user?.username != current.user?.username,
          builder: (context, state) {
            return Text(state.user?.username ?? 'Profile');
          },
        ),
        actions: [
          // Sağ Üst Menü (Engelle / Raporla)
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              if (state.user == null || state.isMyProfile) return const SizedBox.shrink();

              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'block') {
                    _showBlockConfirmation(context, state.user!);
                  } else if (value == 'report') {
                    _showReportDialog(context, state.user!);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'block',
                    child: Row(
                      children: [
                        Icon(
                          state.user!.isBlocked ? Icons.check_circle : Icons.block,
                          color: state.user!.isBlocked ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(state.user!.isBlocked ? t.strings.user.unblock : t.strings.user.block),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'report',
                    child: Row(
                      children: [
                        const Icon(Icons.flag, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(t.strings.user.report),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ToastService.showError(state.errorMessage!);
          }
          if (state.successMessage != null) {
            ToastService.showSuccess(state.successMessage!);
          }
        },
        builder: (context, state) {
          if (state.status == ProfileStatus.loading) {
            return const Center(child: AppIndicator());
          } else if (state.status == ProfileStatus.failure) {
            return Center(child: Text(state.errorMessage ?? t.strings.general.error));
          } else if (state.user != null) {
            final user = state.user!;

            // Eğer kullanıcı engelliyse içeriği gösterme
            if (user.isBlocked) {
              return _BlockedUserView(user: user);
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: _ProfileHeader(user: user),
                  ),
                ];
              },
              // Feed / Post Listesi
              // Not: FeedPage widget'ınızın userId parametresi aldığını varsayıyoruz.
              // Eğer FeedBloc kullanıyorsanız buraya FeedBlocProvider ile sarmalayarak ekleyebilirsiniz.
              body: AppIndicator(),
              //body: FeedPage(userId: user.id, isScrollable: false),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showBlockConfirmation(BuildContext context, UserEntity user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(user.isBlocked ? t.strings.user.unblock : t.strings.user.block),
        content: Text(
          user.isBlocked
              ? t.strings.user.unblock_confirm(name: user.username)
              : t.strings.user.block_confirm(name: user.username),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t.strings.general.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // BlocProvider context'ini kullanmak için ana context'i kullanıyoruz
              context.read<ProfileBloc>().add(BlockUserEvent(user.id));
            },
            child: Text(
              t.strings.general.confirm,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context, UserEntity user) {
    final reasonController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${t.strings.user.report} @${user.username}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: "Sebep (Spam, Taciz vb.)", // "Sebep (Spam, Taciz vb.)"
                hintText: 'Spam, Harassment, etc.',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: "Açıklama", // "Açıklama"
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t.strings.general.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.isNotEmpty) {
                Navigator.pop(dialogContext);
                context.read<ProfileBloc>().add(ReportUserEvent(
                  userId: user.id,
                  reason: reasonController.text,
                  description: descriptionController.text,
                ));
              }
            },
            child: Text(t.strings.general.send),
          ),
        ],
      ),
    );
  }
}

/// 🚫 Engellenmiş Kullanıcı Görünümü
class _BlockedUserView extends StatelessWidget {
  final UserEntity user;

  const _BlockedUserView({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        UserAvatar(user: user, radius: 40),
        const SizedBox(height: 16),
        Text(
          '@${user.username}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Spacer(),
        const Icon(Icons.block, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          t.strings.user.user_is_blocked, // "Bu kullanıcı engellendi"
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
        ),
        TextButton(
          onPressed: () {
            context.read<ProfileBloc>().add(BlockUserEvent(user.id));
          },
          child: Text(t.strings.user.unblock),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}

/// 👤 Profil Başlığı (Avatar, İstatistikler, Butonlar)
class _ProfileHeader extends StatelessWidget {
  final UserEntity user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Kapak Fotoğrafı ve Avatar
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomLeft,
          children: [
            // Kapak
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                image: user.headerImage != null
                    ? DecorationImage(image: NetworkImage(user.headerImage!), fit: BoxFit.cover)
                    : null,
              ),
            ),
            // Avatar
            Positioned(
              bottom: -40,
              left: 16,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 4),
                ),
                child: UserAvatar(user: user, radius: 40),
              ),
            ),
          ],
        ),

        // Sağ Taraf Butonları (Düzenle veya Takip Et)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (context.read<ProfileBloc>().state.isMyProfile)
                OutlinedButton(
                  onPressed: () {
                    context.pushNamed(AppRoutes.editProfile);
                  },
                  child: Text(t.strings.user.edit_profile),
                )
              else ...[
                // Mesaj Butonu
                IconButton(
                  onPressed: () {
                    // Chat sayfasına yönlendir
                    context.pushNamed(AppRoutes.chatDetail, pathParameters: {'id': user.id});
                  },
                  icon: const Icon(Icons.mail_outline),
                  style: IconButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                const SizedBox(width: 8),
                // Takip Butonu
                _FollowButton(user: user),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // İsim ve Bio
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    user.firstName + (user.lastName != null ? ' ${user.lastName}' : ''),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (user.isVerified) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, color: AppColors.primary, size: 20),
                  ],
                ],
              ),
              Text(
                '@${user.username}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              if (user.bio != null && user.bio!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(user.bio!),
              ],

              const SizedBox(height: 12),

              // İstatistikler (Takipçi, Takip)
              Row(
                children: [
                  _StatItem(
                    label: t.strings.profile.following,
                    count: user.stats.followingCount,
                    onTap: () => context.pushNamed(AppRoutes.followingList, pathParameters: {'id': user.id}),
                  ),
                  const SizedBox(width: 16),
                  _StatItem(
                    label: t.strings.profile.followers,
                    count: user.stats.followersCount,
                    onTap: () => context.pushNamed(AppRoutes.followersList, pathParameters: {'id': user.id}),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
      ],
    );
  }
}

class _FollowButton extends StatelessWidget {
  final UserEntity user;

  const _FollowButton({required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (p, c) => p.isFollowActionLoading != c.isFollowActionLoading || p.user?.isFollowing != c.user?.isFollowing || p.user?.isRequested != c.user?.isRequested,
      builder: (context, state) {
        final isFollowing = user.isFollowing; // Modelden gelen
        final isRequested = user.isRequested; // Modelden gelen
        final isLoading = state.isFollowActionLoading;

        String text = t.strings.user.follow;
        Color? bgColor = Colors.black;
        Color fgColor = Colors.white;

        if (isFollowing) {
          text = t.strings.user.following; // "Takip Ediliyor"
          bgColor = Colors.white;
          fgColor = Colors.black;
        } else if (isRequested) {
          text = t.strings.user.requested; // "İstek Gönderildi"
          bgColor = Colors.grey.shade200;
          fgColor = Colors.black;
        }

        return FilledButton(
          onPressed: isLoading
              ? null
              : () {
            context.read<ProfileBloc>().add(ToggleFollowEvent(user.id));
          },
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            side: isFollowing || isRequested ? BorderSide(color: Colors.grey.shade300) : null,
          ),
          child: isLoading
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : Text(text),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int count;
  final VoidCallback onTap;

  const _StatItem({
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(
            '$count',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}