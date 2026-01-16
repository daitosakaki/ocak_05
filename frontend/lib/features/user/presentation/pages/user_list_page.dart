import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/user/presentation/bloc/user_list/user_list_cubit.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/injection_container.dart' as di;
import 'package:super_app/shared/widgets/app_indicator.dart';

class UserListPage extends StatelessWidget {
  final String userId;
  final UserListType type;

  const UserListPage({
    super.key,
    required this.userId,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<UserListCubit>()
        ..fetchUsers(userId: userId, type: type),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            type == UserListType.followers
                ? t.strings.profile.followers // "Followers"
                : t.strings.profile.following, // "Following"
          ),
        ),
        body: BlocBuilder<UserListCubit, UserListState>(
          builder: (context, state) {
            if (state is UserListLoading && (state is! UserListLoaded)) {
              return const Center(child: AppIndicator());
            } else if (state is UserListFailure) {
              return Center(child: Text(state.message));
            } else if (state is UserListLoaded) {
              if (state.users.isEmpty) {
                return Center(child: Text(t.strings.error.no_data));
              }

              return ListView.builder(
                itemCount: state.users.length,
                itemBuilder: (context, index) {
                  final user = state.users[index];
                  return ListTile(
                    leading: UserAvatar(user: user, radius: 24),
                    title: Text(user.username),
                    subtitle: Text(
                      user.firstName + (user.lastName != null ? ' ${user.lastName}' : ''),
                    ),
                    onTap: () {
                      // Listeden bir kullanıcıya tıklanınca profiline git
                      context.pushNamed(
                        AppRoutes.userProfile,
                        pathParameters: {'userId': user.id},
                      );
                    },
                  );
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