// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : my_visit_requests_screen.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : My visit requests list screen (RF-017).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../bloc/visit_request_bloc.dart';
import '../../data/visit_request_repository.dart';
import '../widgets/visit_request_card_widget.dart';
import 'visit_detail_screen.dart';

class MyVisitRequestsScreen extends StatelessWidget {
  const MyVisitRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VisitRequestBloc(
        repository: VisitRequestRepository(),
      )..add(const CargarMisSolicitudes()),
      child: const _MyVisitRequestsView(),
    );
  }
}

class _MyVisitRequestsView extends StatefulWidget {
  const _MyVisitRequestsView();

  @override
  State<_MyVisitRequestsView> createState() => _MyVisitRequestsViewState();
}

class _MyVisitRequestsViewState extends State<_MyVisitRequestsView> {
  String? _filtroEstado;

  final List<String> _estados = [
    'Todos',
    'Pendiente',
    'Autorizada',
    'Rechazada',
    'Cancelada',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseSurface,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCoral,
        title: const Text(
          AppStrings.menuMisSolicitudes,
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _estados.map((estado) {
                  final seleccionado = estado == 'Todos'
                      ? _filtroEstado == null
                      : _filtroEstado == estado;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _filtroEstado =
                                estado == 'Todos' ? null : estado;
                          });
                          context.read<VisitRequestBloc>().add(
                            CargarMisSolicitudes(estado: _filtroEstado),
                          );
                        },
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        child: Ink(
                          height: 36,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: seleccionado
                                ? AppColors.primaryCoral
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: seleccionado
                                  ? AppColors.primaryCoral
                                  : AppColors.headingSky,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              estado,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: seleccionado
                                    ? AppColors.baseSurface
                                    : AppColors.headingDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: BlocBuilder<VisitRequestBloc, VisitRequestState>(
              builder: (context, state) {
                if (state is VisitRequestLoading) {
                  return const LoadingWidget(
                    mensaje: 'Cargando solicitudes...',
                  );
                }

                if (state is VisitRequestError) {
                  return ErrorMessageWidget(
                    mensaje: state.mensaje,
                    onReintentar: () {
                      context.read<VisitRequestBloc>().add(
                        CargarMisSolicitudes(estado: _filtroEstado),
                      );
                    },
                  );
                }

                if (state is MisSolicitudesLoaded) {
                  var solicitudesFiltradas = _filtroEstado == null
                      ? state.solicitudes
                      : state.solicitudes
                          .where(
                            (solicitud) =>
                                solicitud.estado.toLowerCase().trim() ==
                                _filtroEstado!.toLowerCase().trim(),
                          )
                          .toList();

                  if (solicitudesFiltradas.isEmpty) {
                    return Center(
                      child: Text(
                        _mensajeListaVacia(),
                        style: const TextStyle(
                          color: AppColors.neutralGrey,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.paddingPantalla),
                    itemCount: solicitudesFiltradas.length,
                    itemBuilder: (context, index) {
                      final solicitud = solicitudesFiltradas[index];

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.spaceSm,
                        ),
                        child: VisitRequestCardWidget(
                        solicitud: solicitud,
                        onTap: () async {
                          if (solicitud.idSolicitud == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No se pudo abrir el detalle de la solicitud'),
                                backgroundColor: AppColors.actionRed,
                              ),
                            );
                            return;
                          }

                          final actualizo = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VisitDetailScreen(
                                idSolicitud: solicitud.idSolicitud!,
                              ),
                            ),
                          );
                          if (actualizo == true && context.mounted) {
                            context.read<VisitRequestBloc>().add(
                              CargarMisSolicitudes(estado: _filtroEstado),
                            );
                          }
                        },
                      ),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  String _mensajeListaVacia() {
    if (_filtroEstado != null) {
      return 'No tienes solicitudes $_filtroEstado';
    }
    return 'No tienes solicitudes registradas';
  }
}