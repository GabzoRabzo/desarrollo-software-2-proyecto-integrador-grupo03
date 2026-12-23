import 'dart:async';
import 'package:flutter/foundation.dart';

/// Adaptador que conecta un [Stream] (como `AuthBloc.stream`) con `ChangeNotifier`
/// para que `GoRouter.refreshListenable` reevalúe los guardianes de acceso en
/// tiempo real cuando cambia la sesión o el rol del usuario (Guía 04).
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
