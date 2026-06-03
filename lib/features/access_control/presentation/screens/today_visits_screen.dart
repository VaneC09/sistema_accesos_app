// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : today_visits_screen.dart
// Created on  : 27/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Today visits screen for security guard (RF-025).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/presentation/mixins/guard_session_mixin.dart';
import '../../bloc/access_control_bloc.dart';
import '../../data/access_repository.dart';
import '../widgets/visit_list_item_widget.dart';

class TodayVisitsScreen extends StatelessWidget {
  const TodayVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccessControlBloc(
        repository: AccessRepository(),
      ),
      child: const _TodayVisitsView(),
    );
  }
}

class _TodayVisitsView extends StatefulWidget {
  const _TodayVisitsView();

  @override
  State<_TodayVisitsView> createState() => _TodayVisitsViewState();
}

class _TodayVisitsViewState extends State<_TodayVisitsView>
    with GuardSessionMixin {
  final _storage = const FlutterSecureStorage();
  String _telefono = '';

  @override
  void initState() {
    super.initState();
    _cargarTelefonoYVisitas();
  }

  /// Loads locally stored phone and starts BLoC data load
  Future<void> _cargarTelefonoYVisitas() async {
    final tel = await _storage.read(key: AppConfig.claveTelefonoVigilante) ?? '';
    if (mounted) {
      setState(() {
        _telefono = tel;
      });
      if (tel.isNotEmpty) {
        registrarActividad(context);
      }
      context.read<AccessControlBloc>().add(CargarVisitasHoy(telefono: tel));
    }
  }

  /// Reloads data using phone kept in memory
  void _recargar() {
    registrarActividad(context);
    context.read<AccessControlBloc>().add(CargarVisitasHoy(telefono: _telefono));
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
          AppStrings.tituloVisitasHoy,
          style: TextStyle(color: AppColors.baseSurface),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.baseSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.baseSurface,
            ),
            onPressed: _recargar,
          ),
        ],
      ),
      body: BlocBuilder<AccessControlBloc, AccessControlState>(
        builder: (context, state) {
          if (state is AccessControlLoading) {
            return const LoadingWidget(
              mensaje: 'Cargando visitas del día...',
            );
          }

          if (state is AccessControlError) {
            return ErrorMessageWidget(
              mensaje: state.mensaje,
              onReintentar: _recargar,
            );
          }

          if (state is VisitasHoyLoaded) {
            if (state.visitas.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 72,
                      color: AppColors.headingSky,
                    ),
                    SizedBox(height: AppSpacing.md),
                    Text(
                      'No hay visitas programadas para hoy',
                      style: TextStyle(
                        color: AppColors.neutralGrey,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: state.visitas.length,
              itemBuilder: (context, index) {
                return VisitListItemWidget(
                  visita: state.visitas[index],
                  onTap: () {},
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
      ),
    );
  }
}