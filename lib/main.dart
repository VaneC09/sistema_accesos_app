// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : main.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Application entry point; notification polling by role.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'core/layout/system_ui_config.dart';
import 'core/widgets/app_root_safe_area.dart';
import 'core/connection/api_client.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/screens/home_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/vigilante_login_screen.dart';
import 'features/notifications/bloc/notification_bloc.dart';
import 'features/notifications/data/notification_model.dart';
import 'features/notifications/data/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemUiConfig.configure();
  ApiClient.instancia.inicializar();
  await NotificationService.instancia.inicializar();
  runApp(const SistemaAccesosApp());
}

class SistemaAccesosApp extends StatelessWidget {
  const SistemaAccesosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(
            repository: AuthRepository(),
          )..add(VerificarSesion()),
        ),
        BlocProvider(
          create: (_) => NotificationBloc(),
        ),
      ],
      child: const _AppListener(),
    );
  }
}

class _AppListener extends StatefulWidget {
  const _AppListener();

  @override
  State<_AppListener> createState() => _AppListenerState();
}

class _AppListenerState extends State<_AppListener> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    NotificationService.instancia.onNotificacionTocada =
        _manejarToqueNotificacion;

    ApiClient.instancia.onSesionExpirada = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AuthBloc>().add(SessionExpired());
      });
    };
  }

  @override
  void dispose() {
    ApiClient.instancia.onSesionExpirada = null;
    super.dispose();
  }

  /// Only requester and authorizer have a valid Sanctum token.
  /// Guard stores 'vigilante-local' — /notificaciones requires auth:sanctum
  /// and returns 401 with that token.
  bool _rolUsaNotificaciones(String rol) => rol != 'vigilante';

  void _navegarAHome() {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  void _manejarCambioAuth(BuildContext context, AuthState authState) {
    if (authState is AuthAuthenticated) {
      _navegarAHome();
      if (_rolUsaNotificaciones(authState.rol)) {
        context.read<NotificationBloc>().add(
          const IniciarPollingNotificaciones(
            intervalo: Duration(seconds: 15),
          ),
        );
      } else {
        context.read<NotificationBloc>().add(DetenerPollingNotificaciones());
      }
    } else if (authState is AuthUnauthenticated) {
      // Cierre de sesión → detener polling y limpiar estado
      context.read<NotificationBloc>()
        ..add(DetenerPollingNotificaciones())
        ..add(LimpiarNotificaciones());
      _navegarTrasCierreSesion(authState);
    }
  }

  void _navegarTrasCierreSesion(AuthUnauthenticated state) {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    final destino = state.motivo != null
        ? const VigilanteLoginScreen()
        : const LoginScreen();

    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => destino),
      (route) => false,
    );
  }

  void _manejarToqueNotificacion(NotificationModel notificacion) {
    if (!notificacion.leida) {
      context.read<NotificationBloc>().add(
        MarcarNotificacionLeida(idNotificacion: notificacion.id),
      );
    }

    if (!_esNotificacionRegistroVisita(notificacion.tipo)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navegarAHome();
    });
  }

  bool _esNotificacionRegistroVisita(TipoNotificacion tipo) {
    switch (tipo) {
      case TipoNotificacion.visitanteIngreso:
      case TipoNotificacion.visitanteSalida:
      case TipoNotificacion.registroOmitidoSolicitante:
      case TipoNotificacion.noRegistroLlegada:
      case TipoNotificacion.permanenciaExcedida:
      case TipoNotificacion.cierreInstitucionSinSalida:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: _manejarCambioAuth,
      child: MaterialApp(
        title: 'Sistema de Accesos ITT',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        builder: (context, child) => AppRootSafeArea(child: child),
        home: const _SplashScreen(),
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.baseSurface,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primaryCoral),
      ),
    );
  }
}