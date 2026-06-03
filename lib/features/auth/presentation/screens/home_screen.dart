// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : home_screen.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Main menu screen by user role.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth_bloc.dart';
import '../../presentation/dialogs/logout_dialog.dart';
import '../../presentation/mixins/guard_session_mixin.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/new_visit_request_wrapper.dart';
import '../../../visit_request/presentation/screens/my_visit_requests_screen.dart';
import '../../../visit_request/presentation/screens/walk_in_consultation_screen.dart';
import '../../../visit_request/presentation/widgets/current_visit_card.dart';
import '../../../visit_authorization/presentation/screens/authorizations_screen.dart';
import '../../../../core/config/app_config.dart';
import '../../../access_control/bloc/access_control_bloc.dart';
import '../../../access_control/data/access_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../access_control/presentation/dialogs/manual_code_dialog.dart';
import '../../../access_control/presentation/screens/qr_scanner_screen.dart';
import '../../../access_control/presentation/screens/today_visits_screen.dart';
import '../../../access_control/presentation/widgets/qr_result_widget.dart';
import '../../../notifications/presentation/widgets/notification_app_bar_action.dart';
import '../../../notifications/presentation/widgets/extension_notification_listener.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with GuardSessionMixin {
  bool _verificacionSolicitada = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _verificacionSolicitada) return;

      final state = context.read<AuthBloc>().state;

      if (state is AuthAuthenticated) {
        if (state.roles.contains('vigilante')) {
          registrarActividad(context);
        }
      } else {
        _verificacionSolicitada = true;
        context.read<AuthBloc>().add(VerificarSesion());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          escucharSesion(context, state);
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return _buildHome(context, state);
          }

          if (state is AuthError) {
            return Scaffold(
              backgroundColor: AppColors.baseSurface,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.actionRed,
                        size: 64,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Error de Autenticación:\n${state.mensaje}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.actionRed,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ElevatedButton(
                        onPressed: () {
                          context.read<AuthBloc>().add(LogoutRequested());
                        },
                        child: const Text('Volver al Login'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return const Scaffold(
            backgroundColor: AppColors.baseSurface,
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryCoral,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHome(BuildContext context, AuthAuthenticated state) {
    final scaffold = Scaffold(
      backgroundColor: AppColors.baseSurface,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCoral,
        title: Text(
          'Bienvenido, ${state.nombre}',
          style: const TextStyle(
            color: AppColors.baseSurface,
            fontSize: 16,
          ),
        ),
        actions: [
          if (_muestraNotificacionesEnAppBar(state.roles))
            const NotificationAppBarAction(),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.baseSurface,
            ),
            onPressed: () => _onLogoutPressed(context),
          ),
        ],
      ),
      body: Padding(
          padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.headingSky,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  _getRolLabel(state),
                  style: const TextStyle(
                    color: AppColors.deepNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.preguntaAccion,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  children: _getMenuItems(context, state.roles),
                ),
              ),
              if (_muestraVisitasHoySolicitante(state.roles)) ...[
                const SizedBox(height: AppSpacing.md),
                const CurrentVisitCard(
                  modoHome: true,
                  mostrarMensajeSiVacia: false,
                ),
              ],
            ],
          ),
        ),
    );

    if (_muestraNotificacionesEnAppBar(state.roles)) {
      return ExtensionNotificationListener(child: scaffold);
    }
    return scaffold;
  }

  /// Today visits widget only for requester (not guard home).
  bool _muestraVisitasHoySolicitante(List<String> roles) {
    return roles.contains('solicitante') && !roles.contains('vigilante');
  }

  /// Same rule as main polling: pure guard role skips notifications.
  bool _muestraNotificacionesEnAppBar(List<String> roles) {
    if (roles.isEmpty) return false;
    return roles.any((r) => r != 'vigilante');
  }

  String _getRolLabel(AuthAuthenticated state) {
    final roles = state.roles;

    final esSolicitante = roles.contains('solicitante');
    final esAutorizador = roles.contains('autorizador');
    final esVigilante = roles.contains('vigilante');

    if (esVigilante) {
      return 'Vigilante';
    }

    if (esSolicitante && esAutorizador) {
      return 'Empleado / Jefe de Área';
    }

    if (esAutorizador) {
      return 'Jefe de Área / Autorizador';
    }

    if (esSolicitante) {
      return 'Empleado';
    }

    switch (state.rol) {
      case 'solicitante':
        return 'Empleado';
      case 'autorizador':
        return 'Jefe de Área / Autorizador';
      case 'vigilante':
        return 'Vigilante';
      default:
        return state.rol;
    }
  }

  List<Widget> _getMenuItems(BuildContext context, List<String> roles) {
    final esSolicitante = roles.contains('solicitante');
    final esAutorizador = roles.contains('autorizador');
    final esVigilante = roles.contains('vigilante');

    if (esVigilante) {
      return [
        _MenuCard(
          icono: Icons.qr_code_scanner_rounded,
          titulo: AppStrings.menuEscanearQr,
          color: AppColors.primaryCoral,
          onTap: () {
            registrarActividad(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QrScannerScreen()),
            );
          },
        ),
        _MenuCard(
          icono: Icons.list_alt_rounded,
          titulo: AppStrings.menuVisitasHoy,
          color: AppColors.headingDark,
          onTap: () {
            registrarActividad(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TodayVisitsScreen()),
            );
          },
        ),
        _MenuCard(
          icono: Icons.edit_note_rounded,
          titulo: AppStrings.menuRegistroManual,
          color: AppColors.headingSky,
          onTap: () async {
            registrarActividad(context);
            final codigo = await ManualCodeDialog.mostrar(context);

            if (codigo != null && context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => AccessControlBloc(
                      repository: AccessRepository(),
                    ),
                    child: _RegistroManualScreen(codigo: codigo),
                  ),
                ),
              );
            }
          },
        ),
        _MenuCard(
          icono: Icons.help_outline_rounded,
          titulo: 'Visita de Consulta',
          color: AppColors.warningOrange,
          onTap: () {
            registrarActividad(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalkInConsultationScreen()),
            );
          },
        ),
      ];
    }

    final items = <Widget>[];

    if (esSolicitante || esAutorizador) {
      items.addAll([
        _MenuCard(
          icono: Icons.add_circle_outline_rounded,
          titulo: AppStrings.menuNuevaSolicitud,
          color: AppColors.primaryCoral,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NewVisitRequestWrapper()),
          ),
        ),
        _MenuCard(
          icono: Icons.list_alt_rounded,
          titulo: AppStrings.menuMisSolicitudes,
          color: AppColors.headingDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyVisitRequestsScreen()),
          ),
        ),
      ]);
    }

    if (esAutorizador) {
      items.addAll([
        _MenuCard(
          icono: Icons.pending_actions_rounded,
          titulo: AppStrings.menuAutorizarVisitas,
          color: AppColors.successGreen,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AuthorizationsScreen()),
          ),
        ),
      ]);
    }

    if (items.isEmpty) {
      return [
        _MenuCard(
          icono: Icons.add_circle_outline_rounded,
          titulo: AppStrings.menuNuevaSolicitud,
          color: AppColors.primaryCoral,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NewVisitRequestWrapper()),
          ),
        ),
        _MenuCard(
          icono: Icons.list_alt_rounded,
          titulo: AppStrings.menuMisSolicitudes,
          color: AppColors.headingDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyVisitRequestsScreen()),
          ),
        ),
      ];
    }

    return items;
  }

  Future<void> _onLogoutPressed(BuildContext context) async {
    final confirmar = await LogoutDialog.mostrar(context);

    if (confirmar == true && context.mounted) {
      context.read<AuthBloc>().add(LogoutRequested());
    }
  }
}

// ── Registro Manual Screen ─────────────────────────────────────────────────────
class _RegistroManualScreen extends StatefulWidget {
  final String codigo;

  const _RegistroManualScreen({
    required this.codigo,
  });

  @override
  State<_RegistroManualScreen> createState() => _RegistroManualScreenState();
}

class _RegistroManualScreenState extends State<_RegistroManualScreen>
    with GuardSessionMixin {
  final _storage = const FlutterSecureStorage();
  String? _errorDatosVigilante;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      registrarActividad(context);
      _iniciarRegistro();
    });
  }

  Future<void> _iniciarRegistro() async {
    final telefono =
        await _storage.read(key: AppConfig.claveTelefonoVigilante) ?? '';
    final area = await _storage.read(key: AppConfig.claveAreaVigilante) ?? '';

    if (!mounted) return;

    if (telefono.isEmpty) {
      setState(() {
        _errorDatosVigilante =
            'No se encontraron datos del vigilante. Vuelve a identificarte.';
      });
      return;
    }

    context.read<AccessControlBloc>().add(
      RegistroManual(
        codigoNumerico: widget.codigo,
        telefono: telefono,
        area: area,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          escucharSesion(context, state);
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.baseSurface,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCoral,
        title: const Text(
          'Registro manual',
          style: TextStyle(color: AppColors.baseSurface),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.baseSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<AccessControlBloc, AccessControlState>(
        builder: (context, state) {
          if (_errorDatosVigilante != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.actionRed,
                      size: 72,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _errorDatosVigilante!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.actionRed,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Volver'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is AccessControlLoading) {
            return const LoadingWidget(mensaje: 'Validando código...');
          }

          if (state is QrEscaneadoSuccess) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
              child: QrResultWidget(
                resultado: state.resultado,
                onNuevoEscaneo: () => Navigator.pop(context),
              ),
            );
          }

          if (state is AccessControlError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.actionRed,
                      size: 72,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      state.mensaje,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.actionRed,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Volver'),
                    ),
                  ],
                ),
              ),
            );
          }

          return const LoadingWidget(mensaje: 'Procesando...');
        },
      ),
      ),
    );
  }
}

// ── Menu Card ──────────────────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icono,
    required this.titulo,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        splashColor: AppColors.subtleWarm,
        highlightColor: AppColors.subtleWarm,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTactil),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spaceSm,
            vertical: AppSpacing.spaceMd,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icono,
                size: AppSpacing.iconoLarge,
                color: color,
              ),
              const SizedBox(height: AppSpacing.spaceXs),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.neutralGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}