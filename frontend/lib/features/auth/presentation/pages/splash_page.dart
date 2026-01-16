import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/router/app_routes.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_state.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          if (state.user != null && !state.user!.isOnboarded) {
            context.go(AppRoutes.onboarding);
          } else {
            context.go(AppRoutes.home);
          }
        } else if (state.status == AuthStatus.unauthenticated) {
          context.go(AppRoutes.login);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Uygulama Logonuz Buraya Gelebilir
              const FlutterLogo(size: 256),
              const SizedBox(height: 64),

              Text("bitimsiz", style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.primary)),
              const SizedBox(height: 64),
              AppIndicator(size: 48)
            ],
          ),
        ),
      ),
    );
  }
}
