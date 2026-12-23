import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rcu_movil_unsaac/core/config/api_config.dart';
import 'package:rcu_movil_unsaac/core/config/firebase_status.dart';
import 'package:rcu_movil_unsaac/core/l10n/app_language.dart';
import 'package:rcu_movil_unsaac/core/l10n/locale_cubit.dart';
import 'package:rcu_movil_unsaac/core/navigation/app_router.dart';
import 'package:rcu_movil_unsaac/core/theme/app_theme.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_cubit.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_preferences.dart';
import 'package:rcu_movil_unsaac/core/theme/theme_state.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:rcu_movil_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:rcu_movil_unsaac/features/media/data/repositories/cloudinary_image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/data/repositories/local_fallback_image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/media/domain/repositories/image_upload_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/firestore_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/data/repositories/in_memory_ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/domain/repositories/ticket_repository.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:rcu_movil_unsaac/features/tickets/presentation/bloc/tickets_event.dart';

/// Widget raíz de **RCU Móvil UNSAAC**.
///
/// Centraliza la inyección de dependencias ([MultiRepositoryProvider] y
/// [MultiBlocProvider]), la configuración de tema Material 3, el idioma activo
/// (ES / QU / EN) y el enrutamiento declarativo protegido por roles ([GoRouter]).
class RcuMovilApp extends StatefulWidget {
  const RcuMovilApp({
    super.key,
    required this.firebaseStatus,
    this.authRepository,
    this.ticketRepository,
    this.imageUploadRepository,
    this.authBloc,
    this.themePreferences,
    this.localePreferences,
    this.initialThemeMode = ThemeMode.system,
    this.initialSeedColor = AppTheme.defaultSeed,
    this.initialLanguage = AppLanguage.es,
    this.router,
  });

  final FirebaseStatus firebaseStatus;
  final AuthRepository? authRepository;
  final TicketRepository? ticketRepository;
  final ImageUploadRepository? imageUploadRepository;
  final AuthBloc? authBloc;
  final ThemePreferences? themePreferences;
  final LocalePreferences? localePreferences;
  final ThemeMode initialThemeMode;
  final Color initialSeedColor;
  final AppLanguage initialLanguage;
  final GoRouter? router;

  @override
  State<RcuMovilApp> createState() => _RcuMovilAppState();
}

class _RcuMovilAppState extends State<RcuMovilApp> {
  late final AuthRepository _authRepository;
  late final TicketRepository _ticketRepository;
  late final ImageUploadRepository _imageUploadRepository;
  late final AuthBloc _authBloc;
  late final TicketsBloc _ticketsBloc;
  late final GoRouter _router;
  late final bool _ownsAuthBloc;
  late final bool _ownsRouter;

  @override
  void initState() {
    super.initState();
    _authRepository = widget.authRepository ??
        (widget.firebaseStatus.isReady
            ? _createFirebaseOrLocal()
            : InMemoryAuthRepository());

    _ticketRepository = widget.ticketRepository ??
        (widget.firebaseStatus.isReady
            ? _createFirestoreOrLocal()
            : InMemoryTicketRepository());

    _imageUploadRepository = widget.imageUploadRepository ??
        (ApiConfig.isCloudinaryConfigured
            ? CloudinaryImageUploadRepository()
            : const LocalFallbackImageUploadRepository());

    _ownsAuthBloc = widget.authBloc == null;
    _authBloc = widget.authBloc ??
        (AuthBloc(repository: _authRepository)..add(const AuthStarted()));

    _ticketsBloc = TicketsBloc(repository: _ticketRepository);
    final initialAuthState = _authBloc.state;
    if (initialAuthState is AuthAuthenticated) {
      _ticketsBloc.add(TicketsWatchRequested(initialAuthState.user));
    }

    _ownsRouter = widget.router == null;
    _router = widget.router ??
        createAppRouter(
          authBloc: _authBloc,
          firebaseStatus: widget.firebaseStatus,
        );
  }

  static AuthRepository _createFirebaseOrLocal() {
    try {
      return FirebaseAuthRepository();
    } catch (_) {
      return InMemoryAuthRepository();
    }
  }

  static TicketRepository _createFirestoreOrLocal() {
    try {
      return FirestoreTicketRepository();
    } catch (_) {
      return InMemoryTicketRepository();
    }
  }

  @override
  void dispose() {
    if (_ownsRouter) _router.dispose();
    _ticketsBloc.close();
    if (_ownsAuthBloc) _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<TicketRepository>.value(value: _ticketRepository),
        RepositoryProvider<ImageUploadRepository>.value(
          value: _imageUploadRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              initialMode: widget.initialThemeMode,
              initialSeedColor: widget.initialSeedColor,
              preferences: widget.themePreferences,
            ),
          ),
          BlocProvider(
            create: (_) => LocaleCubit(
              initialLanguage: widget.initialLanguage,
              preferences: widget.localePreferences,
            ),
          ),
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider<TicketsBloc>.value(value: _ticketsBloc),
        ],
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              curr is AuthAuthenticated &&
              (prev is! AuthAuthenticated || prev.user != curr.user),
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              _ticketsBloc.add(TicketsWatchRequested(state.user));
            }
          },
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp.router(
                title: 'RCU Móvil UNSAAC',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(seedColor: themeState.seedColor),
                darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
                themeMode: themeState.mode,
                routerConfig: _router,
              );
            },
          ),
        ),
      ),
    );
  }
}
