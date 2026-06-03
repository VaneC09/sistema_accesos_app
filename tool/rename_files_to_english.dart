// ignore_for_file: avoid_print
// Renames Spanish Dart filenames to English and updates imports + symbols.

import 'dart:io';

/// basename → new basename
const fileRenames = <String, String>{
  'flujo_acceso_estados.dart': 'access_flow_states.dart',
  'edificios_catalog.dart': 'buildings_catalog.dart',
  'edificio_autocomplete_field.dart': 'building_autocomplete_field.dart',
  'nueva_solicitud_wrapper.dart': 'new_visit_request_wrapper.dart',
  'correo_visitante_validator.dart': 'visitor_email_validator.dart',
  'visitas_hoy_screen.dart': 'today_visits_screen.dart',
  'visitas_hoy_rules.dart': 'today_visits_rules.dart',
  'vigilante_login_screen.dart': 'guard_login_screen.dart',
  'vigilante_session_mixin.dart': 'guard_session_mixin.dart',
  'vigilante_session_context.dart': 'guard_session_context.dart',
  'sesion_estado.dart': 'session_state.dart',
  'notificaciones_pagina.dart': 'notifications_page.dart',
  'autorizaciones_screen.dart': 'authorizations_screen.dart',
  'solicitud_pre_registro_service.dart': 'visit_pre_registration_service.dart',
  'visitante_enriquecimiento.dart': 'visitor_enrichment.dart',
  'visitante_lookup_datasource.dart': 'visitor_lookup_datasource.dart',
  'visitante_lookup_model.dart': 'visitor_lookup_model.dart',
  'visitante_form_widget.dart': 'visitor_form_widget.dart',
  'solicitud_card_widget.dart': 'visit_request_card_widget.dart',
  'visita_actual_resolver.dart': 'current_visit_resolver.dart',
  'visita_actual_card.dart': 'current_visit_card.dart',
  'cancelacion_visita_rules.dart': 'visit_cancellation_rules.dart',
  'cancelacion_solicitud_result.dart': 'visit_cancellation_result.dart',
  'qr_envio_visita_rules.dart': 'visit_qr_send_rules.dart',
  'ventana_tolerancia_rules.dart': 'tolerance_window_rules.dart',
  'mis_solicitudes_screen.dart': 'my_visit_requests_screen.dart',
  'solicitante_visita_actual_screen.dart': 'host_current_visit_screen.dart',
  'consulta_screen.dart': 'walk_in_consultation_screen.dart',
  'consulta_bloc.dart': 'consultation_bloc.dart',
  'consulta_model.dart': 'consultation_model.dart',
  'consulta_datasource.dart': 'consultation_datasource.dart',
  'consulta_repository.dart': 'consultation_repository.dart',
  'exclusion_visitante_dialog.dart': 'visitor_exclusion_dialog.dart',
  'error_usuario_dialog.dart': 'user_error_dialog.dart',
};

/// Old symbol → new symbol (order: longest names first applied in script)
const symbolRenames = <String, String>{
  'SolicitudPreRegistroResultado': 'VisitPreRegistrationResult',
  'SolicitudPreRegistroService': 'VisitPreRegistrationService',
  'VisitanteEnriquecimientoService': 'VisitorEnrichmentService',
  'VisitanteEnriquecimientoResult': 'VisitorEnrichmentResult',
  'VisitanteEnriquecimiento': 'VisitorEnrichment',
  'VisitanteLookupDatasource': 'VisitorLookupDatasource',
  'VisitanteLookupModel': 'VisitorLookupModel',
  'VisitanteFormWidget': 'VisitorFormWidget',
  'SolicitudCardWidget': 'VisitRequestCardWidget',
  'SolicitanteVisitaActualScreen': 'HostCurrentVisitScreen',
  'CancelacionSolicitudResult': 'VisitCancellationResult',
  'CancelacionVisitaRules': 'VisitCancellationRules',
  'EdificioAutocompleteField': 'BuildingAutocompleteField',
  '_EdificioAutocompleteFieldState': '_BuildingAutocompleteFieldState',
  'NuevaSolicitudWrapper': 'NewVisitRequestWrapper',
  'CorreoVisitanteValidator': 'VisitorEmailValidator',
  'FlujoAccesoEstados': 'AccessFlowStates',
  'EdificiosCatalog': 'BuildingsCatalog',
  'NotificacionesPagina': 'NotificationsPage',
  'AutorizacionesScreen': 'AuthorizationsScreen',
  '_AutorizacionesView': '_AuthorizationsView',
  'VigilanteLoginScreen': 'GuardLoginScreen',
  '_VigilanteLoginScreenState': '_GuardLoginScreenState',
  'VigilanteSessionMixin': 'GuardSessionMixin',
  'VigilanteSessionContext': 'GuardSessionContext',
  'VisitasHoyScreen': 'TodayVisitsScreen',
  '_VisitasHoyViewState': '_TodayVisitsViewState',
  '_VisitasHoyView': '_TodayVisitsView',
  'VisitasHoyRules': 'TodayVisitsRules',
  'SesionEstado': 'SessionState',
  'VisitaActualResolver': 'CurrentVisitResolver',
  'VisitaActualCard': 'CurrentVisitCard',
  '_VisitaActualCardState': '_CurrentVisitCardState',
  'QrEnvioVisitaRules': 'VisitQrSendRules',
  'VentanaToleranciaRules': 'ToleranceWindowRules',
  'MisSolicitudesScreen': 'MyVisitRequestsScreen',
  '_MisSolicitudesViewState': '_MisSolicitudesViewState',
  '_MisSolicitudesView': '_MyVisitRequestsView',
  'ConsultaRequestModel': 'ConsultationRequestModel',
  'ConsultaResponseModel': 'ConsultationResponseModel',
  'ConsultaDatasource': 'ConsultationDatasource',
  'ConsultaRepository': 'ConsultationRepository',
  'ConsultaSubmitted': 'ConsultationSubmitted',
  'ConsultaSuccess': 'ConsultationSuccess',
  'ConsultaLoading': 'ConsultationLoading',
  'ConsultaInitial': 'ConsultationInitial',
  'ConsultaError': 'ConsultationError',
  'ConsultaReset': 'ConsultationReset',
  'ConsultaScreen': 'WalkInConsultationScreen',
  '_ConsultaViewState': '_WalkInConsultationViewState',
  '_ConsultaView': '_WalkInConsultationView',
  'ConsultaBloc': 'ConsultationBloc',
  'ConsultaEvent': 'ConsultationEvent',
  'ConsultaState': 'ConsultationState',
  'mostrarDialogoExclusionVisitante': 'showVisitorExclusionDialog',
  'mostrarDialogoErrorUsuario': 'showUserErrorDialog',
  'mensajeIndicaExclusion': 'messageIndicatesExclusion',
};

void main() {
  final root = Directory.current;
  final lib = Directory('lib');
  if (!lib.existsSync()) {
    print('Run from project root.');
    exit(1);
  }

  final moves = <File, String>{};
  for (final entity in lib.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final base = entity.uri.pathSegments.last;
    final target = fileRenames[base];
    if (target == null) continue;
    final newPath = entity.path.replaceAll(RegExp(r'[^/\\]+$'), target);
    if (newPath == entity.path) continue;
    moves[entity] = newPath;
  }

  for (final entry in moves.entries) {
    final dest = File(entry.value);
    dest.parent.createSync(recursive: true);
    if (dest.existsSync()) {
      print('Skip (exists): ${entry.value}');
      continue;
    }
    entry.key.renameSync(entry.value);
    print('Renamed: ${entry.key.path} → ${entry.value}');
  }

  final dirs = [
    Directory('lib'),
    if (Directory('tool').existsSync()) Directory('tool'),
    if (Directory('test').existsSync()) Directory('test'),
  ];

  var filesUpdated = 0;
  for (final dir in dirs) {
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains('rename_files_to_english')) continue;

      var content = entity.readAsStringSync();
      final original = content;

      for (final e in fileRenames.entries) {
        content = content.replaceAll(e.key, e.value);
      }

      final sortedSymbols = symbolRenames.entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length));
      for (final e in sortedSymbols) {
        content = content.replaceAll(e.key, e.value);
      }

      if (content != original) {
        entity.writeAsStringSync(content);
        filesUpdated++;
      }
    }
  }

  print('Updated $filesUpdated Dart file(s) (imports + symbols).');
  print('Run: dart analyze lib');
}
