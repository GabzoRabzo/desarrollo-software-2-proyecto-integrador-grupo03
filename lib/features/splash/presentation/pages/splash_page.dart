import 'package:flutter/material.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';

/// Pantalla de transición inicial institucional UNSAAC (estilo Unidad I).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.sidebarGradient),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppTheme.heraldicGold,
                      width: 2.5,
                    ),
                  ),
                  child: Image.asset(
                    'assets/images/logounsaac_hd.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.router_rounded,
                      size: 42,
                      color: AppTheme.defaultSeed,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  s.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.odsBadge,
                  style: const TextStyle(
                    color: Color(0xFFF2D98B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(
                  color: AppTheme.heraldicGold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
