import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_state.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

enum SocialLoginProvider { google, apple }

class SocialLoginPage extends StatelessWidget {
  final SocialLoginProvider provider;

  const SocialLoginPage({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          Navigator.of(context).pop();
        } else if (state.status == AuthStatus.error) {
          ToastService.showError(state.errorMessage ?? 'An unknown error occurred.');
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("bitimsiz", style: Theme.of(context).textTheme.displayLarge,),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 30.0),
                child: AppIndicator(),
              ),
              if (provider == SocialLoginProvider.google) const Icon(Icons.g_mobiledata, size: 100),
              if (provider == SocialLoginProvider.apple) const Icon(Icons.apple, size: 100),
            ],
          ),
        ),
      ),
    );
  }
}
