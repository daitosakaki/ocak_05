import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:super_app/config/router/app_router.dart';
import 'package:super_app/config/theme/app_theme.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/shared/widgets/toast_service.dart';
import 'injection_container.dart' as di;

import 'features/auth/presentation/bloc/auth_status/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_status/auth_event.dart';
import 'injection_container.dart';

class SuperApp extends StatelessWidget {
  const SuperApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = di.sl<AppRouter>();

    // Global Bloc'ları burada tanımlıyoruz (Auth, Theme, Internet vb.)
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          // Uygulama açılır açılmaz oturum kontrolü yap
          create: (context) => sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
      ],
      // Slang TranslationProvider bootstrap içinde sarmalanmıştı ama 
      // iç içe olmasında sorun yoktur, erişim kolaylığı sağlar.
      // Ancak bootstrap'te zaten TranslationProvider var, 
      // burada direkt MaterialApp'e geçebiliriz.
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            scaffoldMessengerKey: ToastService.messengerKey,
            title: 'Super App',
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter.router,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          );
        },
      ),
    );
  }
}