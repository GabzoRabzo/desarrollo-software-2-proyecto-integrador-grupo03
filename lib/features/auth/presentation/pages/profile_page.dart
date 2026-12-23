import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rcu_movil_unsaac/core/config/api_config.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_state.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Pantalla de perfil, permisos activos por rol, selector de 3 idiomas (ES/QU/EN),
/// personalización de tema Material 3 y cierre de sesión.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.firebaseStatus,
  });

  final FirebaseStatus firebaseStatus;

  Future<void> _confirmSignOut(BuildContext context, AppStrings s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.signOutConfirmTitle),
        content: Text(s.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.signOut),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  List<String> _permissionsForRole(UserRole role) {
    return switch (role) {
      UserRole.requester => const [
          'Crear reportes con evidencia fotográfica y código QR.',
          'Consultar el seguimiento y línea de tiempo de sus propios tickets.',
          'Cancelar tickets propios mientras estén en estado Pendiente.',
        ],
      UserRole.technician => const [
          'Ver la bandeja visual de incidencias de su área técnica.',
          'Autoasignarse tickets pendientes y avanzar estados de atención.',
          'Cerrar tickets registrando solución obligatoria y foto de reparación.',
          'Visualizar el Panel Analítico de la Oficina RCU.',
        ],
      UserRole.admin => const [
          'Supervisar globalmente todas las incidencias de todas las áreas.',
          'Asignar o reasignar técnicos y modificar prioridad previa a asignación.',
          'Acceder al Panel Analítico completo y exportar reportes CSV agregados.',
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final authState = context.watch<AuthBloc>().state;
    final activeLang = context.watch<LocaleCubit>().state;

    if (authState is! AuthAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.profileTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Tarjeta de identidad institucional y rol
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      user.role == UserRole.admin
                          ? Icons.admin_panel_settings_rounded
                          : user.role == UserRole.technician
                              ? Icons.build_rounded
                              : Icons.person_rounded,
                      size: 30,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.office,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.roleLabel(user.role.name),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Matriz de permisos del rol actual
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.rolePermissionsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final perm in _permissionsForRole(user.role))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              perm,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Selector en vivo de los 3 idiomas (Español / Quechua / Inglés)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.translate_rounded,
                          size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.languageSectionTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppLanguage>(
                    segments: [
                      for (final lang in AppLanguage.values)
                        ButtonSegment(
                          value: lang,
                          label: Text(lang.shortLabel),
                        ),
                    ],
                    selected: {activeLang},
                    onSelectionChanged: (sel) =>
                        context.read<LocaleCubit>().setLanguage(sel.first),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeLang.nativeName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Selector de tema Material 3 y color semilla UNSAAC
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined,
                              size: 20, color: scheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.themeSectionTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(s.themeLight),
                            icon: const Icon(Icons.light_mode_rounded, size: 16),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(s.themeDark),
                            icon: const Icon(Icons.dark_mode_rounded, size: 16),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(s.themeSystem),
                            icon: const Icon(Icons.brightness_auto_rounded,
                                size: 16),
                          ),
                        ],
                        selected: {themeState.mode},
                        onSelectionChanged: (sel) =>
                            context.read<ThemeCubit>().setMode(sel.first),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final option in AppTheme.availableSeeds)
                            ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor: option.color,
                                radius: 8,
                              ),
                              label: Text(option.name),
                              selected: themeState.seedColor == option.color,
                              onSelected: (_) => context
                                  .read<ThemeCubit>()
                                  .setSeedColor(option.color),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Estado de integraciones externas (Firebase y Cloudinary)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estado de servicios (Modo híbrido)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• Firebase: ${firebaseStatus.isReady ? "Conectado" : "Modo local en memoria (listo para google-services.json)"}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '• Cloudinary REST: ${ApiConfig.isCloudinaryConfigured ? "Configurado por --dart-define" : "Respaldo local activo (listo para CLOUDINARY_CLOUD_NAME)"}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
            ),
            onPressed: () => _confirmSignOut(context, s),
            icon: const Icon(Icons.logout_rounded),
            label: Text(s.signOut),
          ),
        ],
      ),
    );
  }
}
