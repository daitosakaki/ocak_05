import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/user/data/models/user_model.dart';
import 'package:super_app/features/user/presentation/bloc/follow_requests/follow_requests_bloc.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/injection_container.dart' as di;
import 'package:super_app/shared/widgets/app_indicator.dart';

class FollowRequestsPage extends StatelessWidget {
  const FollowRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<FollowRequestsBloc>()..add(LoadFollowRequests()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.strings.user.follow_requests), // "Follow Requests"
        ),
        body: BlocBuilder<FollowRequestsBloc, FollowRequestsState>(
          builder: (context, state) {
            if (state.status == FollowRequestsStatus.loading) {
              return const Center(child: AppIndicator());
            } else if (state.status == FollowRequestsStatus.error) {
              return Center(child: Text(state.errorMessage));
            } else if (state.status == FollowRequestsStatus.loaded) {
              if (state.requests.isEmpty) {
                return Center(child: Text(t.strings.general.no_data));
              }

              return ListView.builder(
                itemCount: state.requests.length,
                itemBuilder: (context, index) {
                  // Backend'den { requestId, user: {...}, createdAt } dönüyor
                  final req = state.requests[index];
                  // Dinamik map'ten User modeline çeviri (Basit çözüm)
                  final userMap = req['user'];
                  final user = UserModel.fromJson(userMap);

                  return ListTile(
                    leading: UserAvatar(user: user, radius: 24),
                    title: Text(user.username),
                    subtitle: Text(user.firstName),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Reddet
                        IconButton(
                          onPressed: () {
                            context.read<FollowRequestsBloc>().add(RejectFollowRequest(user.id));
                          },
                          icon: const Icon(Icons.close, color: Colors.red),
                        ),
                        // Kabul Et
                        IconButton(
                          onPressed: () {
                            context.read<FollowRequestsBloc>().add(AcceptFollowRequest(user.id));
                          },
                          icon: const Icon(Icons.check, color: Colors.green),
                        ),
                      ],
                    ),
                    onTap: () {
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