import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/auth_status/auth_event.dart';
import 'package:super_app/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:super_app/features/auth/presentation/bloc/login/login_state.dart';
import 'package:super_app/features/auth/presentation/pages/social_login_page.dart';
import 'package:super_app/injection_container.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<LoginBloc>(),
      child: Scaffold(
        appBar: AppBar(title: Text(t.strings.auth.login.title)),
        body: BlocConsumer<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state.status == LoginStatus.failure) {
              ToastService.showWarning(state.errorMessage ?? 'Authentication Failure');
            }
          },
          builder: (context, state) {
            if (state.status == LoginStatus.loading) {
              return AppIndicator();
            }

            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const SocialLoginPage(provider: SocialLoginProvider.google),
                      ));
                      context.read<AuthBloc>().add(AuthGoogleLoginRequested());
                    },
                    icon: const Icon(AppIcons.google),
                    label: Text(t.strings.auth.login.sign_in_with_google),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const SocialLoginPage(provider: SocialLoginProvider.apple),
                      ));
                      context.read<AuthBloc>().add(AuthAppleLoginRequested());
                    },
                    icon: const Icon(AppIcons.apple),
                    label: Text(t.strings.auth.login.sign_in_with_apple),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
