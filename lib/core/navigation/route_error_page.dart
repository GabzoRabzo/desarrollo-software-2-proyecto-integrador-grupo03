import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';

/// Pantalla 404 controlada cuando se intenta abrir una ruta desconocida.
class RouteErrorPage extends StatelessWidget {
  const RouteErrorPage({super.key, this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wrong_location_outlined, size: 64, color: scheme.error),
              const SizedBox(height: 16),
              Text(
                s.routeNotFoundTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                s.routeNotFoundBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.myReports),
                icon: const Icon(Icons.home_rounded),
                label: Text(s.backHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
