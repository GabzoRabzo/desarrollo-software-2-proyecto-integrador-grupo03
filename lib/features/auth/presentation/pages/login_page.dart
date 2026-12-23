import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_strings.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_routes.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/auth_validators.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';

/// Pantalla de inicio de sesión con soporte trilingüe (ES/QU/EN), accesibilidad
/// Material 3, recuperación de contraseña y accesos demo en modo local.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.showDemoShortcuts = true,
  });

  /// Muestra accesos rápidos para los 3 roles sintéticos cuando Firebase no está activo.
  final bool showDemoShortcuts;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          AuthLoginRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _fillDemo(String email) {
    _emailController.text = email;
    _passwordController.text = 'rcu123';
    _submit();
  }

  Future<void> _showForgotPasswordDialog(AppStrings s) async {
    final resetController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final dialogFormKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.resetPasswordTitle),
        content: Form(
          key: dialogFormKey,
          child: TextFormField(
            controller: resetController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: s.emailLabel,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (v) => AuthValidators.validateEmail(v, s),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () {
              if (dialogFormKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, true);
              }
            },
            child: Text(s.send),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context
          .read<AuthBloc>()
          .add(AuthPasswordResetRequested(resetController.text.trim()));
    }
    resetController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeLang = context.watch<LocaleCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          // Selector rápido de idioma (ES / QU / EN) accesible desde el login
          Semantics(
            label: s.languageSectionTitle,
            button: true,
            child: PopupMenuButton<AppLanguage>(
              tooltip: s.languageSectionTitle,
              initialValue: activeLang,
              onSelected: (lang) =>
                  context.read<LocaleCubit>().setLanguage(lang),
              itemBuilder: (_) => [
                for (final lang in AppLanguage.values)
                  PopupMenuItem(
                    value: lang,
                    child: Text('${lang.shortLabel} · ${lang.nativeName}'),
                  ),
              ],
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate_rounded, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      activeLang.shortLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => curr is AuthUnauthenticated && prev != curr,
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            final msg = state.errorMessage ?? state.infoMessage;
            if (msg != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(msg)));
            }
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final isLoading = authState is AuthLoading;

            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 34,
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(
                                Icons.router_rounded,
                                size: 36,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            s.loginTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Chip(
                              avatar: Icon(
                                Icons.public_rounded,
                                size: 16,
                                color: scheme.primary,
                              ),
                              label: Text(
                                s.odsBadge,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: s.emailLabel,
                              hintText: 'usuario@unsaac.edu.pe',
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (v) =>
                                AuthValidators.validateEmail(v, s),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: s.passwordLabel,
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Mostrar contraseña'
                                    : 'Ocultar contraseña',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                AuthValidators.validatePassword(v, s),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => _showForgotPasswordDialog(s),
                              child: Text(s.forgotPassword),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: isLoading ? null : _submit,
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    s.loginTitle,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                s.noAccountPrompt,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () => context
                                        .pushNamed(AppRoutes.registerName),
                                child: Text(s.registerAction),
                              ),
                            ],
                          ),
                          if (widget.showDemoShortcuts) ...[
                            const Divider(height: 28),
                            Text(
                              s.demoAccountsTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.person_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.roleLabel('requester')),
                                  onPressed: isLoading
                                      ? null
                                      : () => _fillDemo(
                                            InMemoryAuthRepository
                                                .demoRequester.email,
                                          ),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.build_outlined,
                                    size: 18,
                                  ),
                                  label: Text(s.roleLabel('technician')),
                                  onPressed: isLoading
                                      ? null
                                      : () => _fillDemo(
                                            InMemoryAuthRepository
                                                .demoTechnician.email,
                                          ),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.admin_panel_settings_outlined,
                                    size: 18,
                                  ),
                                  label: Text(s.roleLabel('admin')),
                                  onPressed: isLoading
                                      ? null
                                      : () => _fillDemo(
                                            InMemoryAuthRepository
                                                .demoAdmin.email,
                                          ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
