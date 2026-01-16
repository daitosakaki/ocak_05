// lib/config/router/go_router_refresh_stream.dart

import 'dart:async';
import 'package:flutter/foundation.dart';

/// Bu sınıf, bir Stream'i (AuthBloc stream'i gibi) dinler ve
/// her yeni veri geldiğinde GoRouter'ı tetikler.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}