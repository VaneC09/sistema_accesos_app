// ignore_for_file: avoid_print
// Translates Spanish /// doc comments and Description prologue lines to English.

import 'dart:io';

void main() {
  final replacements = _docReplacements();
  final descriptions = _descriptionByFile();
  var files = 0;
  var changes = 0;

  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (path.contains('app_localizations')) continue;

    var content = entity.readAsStringSync();
    final original = content;

    for (final e in replacements.entries) {
      content = content.replaceAll(e.key, e.value);
    }
    for (final e in _sectionCommentReplacements.entries) {
      content = content.replaceAll(e.key, e.value);
    }

    final fileName = path.split('/').last;
    if (descriptions.containsKey(fileName)) {
      content = content.replaceFirst(
        RegExp(r'// Description : .*'),
        '// Description : ${descriptions[fileName]}',
      );
    }

    content = content.replaceAll(
      'walk-in walk-in consultation visittion visit',
      'walk-in consultation visit',
    );

    if (content != original) {
      entity.writeAsStringSync(content);
      files++;
      changes++;
    }
  }

  print('Updated $files file(s).');
}

Map<String, String> _descriptionByFile() => {
  'main.dart':
      'Application entry point; notification polling by role.',
  'core_exports.dart': 'Central barrel exports for /core.',
  'app_config.dart': 'Global application configuration (MPF §6.5).',
  'app_routers.dart': 'Centralized app routes (MPF §6.5).',
  'app_colors.dart': 'Institutional OMEGA color palette (MPF §7.7.1).',
  'app_strings.dart': 'Centralized UI strings (MPF §6.4).',
  'app_logger.dart': 'Centralized logging (MPF-OMEGA-05 §6.6).',
  'api_client.dart': 'Central HTTP client with Dio; PATCH support.',
  'api_response_helper.dart': 'Laravel API response parsing helpers.',
  'json_compat.dart': 'Tolerant JSON parsing for Laravel compatibility.',
  'correo_visitante_validator.dart': 'Visitor email validation rules.',
  'base_repository.dart': 'Base repository with error mapping.',
  'base_usecase.dart': 'Reusable base use case (MPF §6.1).',
  'flujo_acceso_estados.dart': 'Visit access state flow constants.',
  'edificios_catalog.dart': 'Building catalog for meeting locations.',
  'system_ui_config.dart': 'System UI and app bar configuration.',
  'error_widget.dart': 'Reusable institutional error widget (MPF §7.4).',
  'loading_widget.dart': 'Reusable loading widget (MPF §7.1.6).',
  'nueva_solicitud_wrapper.dart': 'Wrapper injecting visit request BLoC.',
  'edificio_autocomplete_field.dart': 'Building autocomplete form field.',
  'app_root_safe_area.dart': 'Root safe-area wrapper for routes.',
  'l10n_extension.dart': 'Short access to localized strings (MPF §6.4).',
  'l10n_fallback.dart': 'Spanish fallback strings without BuildContext.',
  'auth_exports.dart': 'Auth module barrel exports (MPF §3.4).',
  'auth_bloc.dart': 'Authentication state for all roles.',
  'auth_validator.dart': 'Auth business validation (RF-009, RF-010).',
  'auth_session_service.dart': 'Security guard session lifecycle.',
  'sesion_estado.dart': 'Unified security guard session state enum.',
  'vigilante_session_context.dart': 'Security guard phone/area session context.',
  'auth_model.dart': 'Auth data models.',
  'auth_datasource.dart': 'Auth remote data source (RF-009, RF-010).',
  'auth_repository.dart': 'Auth repository (RF-009–RF-012).',
  'login_screen.dart': 'User login screen (RF-009–RF-012).',
  'vigilante_login_screen.dart': 'Security guard login screen (MPF §7.1.5).',
  'home_screen.dart': 'Main menu screen by user role.',
  'phone_resolver.dart': 'SIM phone number resolver helper.',
  'auth_header_widget.dart': 'Reusable auth screen header (MPF §7.2).',
  'vigilante_session_mixin.dart': 'Mixin for security guard screens.',
  'logout_dialog.dart': 'Logout confirmation dialog (RF-012).',
  'access_control_exports.dart': 'Access control module barrel.',
  'access_control_bloc.dart': 'Access control BLoC (RF-022, RF-025).',
  'access_model.dart': 'Access scan data models.',
  'access_datasource.dart': 'Access control API data source.',
  'access_repository.dart': 'Access control repository.',
  'qr_validator.dart': 'QR validation for access control.',
  'qr_scan_mensajes.dart': 'UX copy for QR scan results.',
  'visitas_hoy_rules.dart': 'Today visits list business rules.',
  'access_registration_handler.dart': 'Recovery when scan validates but save fails.',
  'qr_scanner_screen.dart': 'QR scanner screen for security guard (RF-022).',
  'visitas_hoy_screen.dart': 'Today visits screen for security guard (RF-025).',
  'visit_list_item_widget.dart': 'Today visit list item widget (RF-025).',
  'qr_result_widget.dart': 'QR scan result display widget.',
  'manual_code_dialog.dart': 'Manual access code entry dialog (RF-039).',
  'notification_exports.dart': 'Notifications module barrel.',
  'notification_bloc.dart': 'Notifications BLoC with polling (RF-023).',
  'notification_model.dart': 'Notification data models.',
  'notification_datasource.dart': 'Notifications API data source.',
  'notification_repository.dart': 'Notifications repository (Laravel API).',
  'notification_service.dart': 'Firebase + local push notification service.',
  'notifications_screen.dart': 'Notifications list screen (RF-023).',
  'notification_app_bar_action.dart': 'App bar notification action widget.',
  'notificaciones_pagina.dart': 'Paginated notifications DTO.',
  'qr_generation_exports.dart': 'QR generation module barrel.',
  'qr_generation_bloc.dart': 'QR generation BLoC (RF-021, RF-032).',
  'qr_generation_validator.dart': 'QR send/renew validation rules.',
  'qr_generation_model.dart': 'QR generation data models.',
  'qr_generation_datasource.dart': 'QR generation API data source.',
  'qr_generation_repository.dart': 'QR generation repository.',
  'qr_detail_screen.dart': 'QR detail and send screen.',
  'qr_display_widget.dart': 'QR code display widget.',
  'qr_actions_widget.dart': 'QR action buttons widget.',
  'send_qr_dialog.dart': 'Confirm QR send dialog (RF-021).',
  'qr_extension_exports.dart': 'QR extension module barrel.',
  'qr_extension_bloc.dart': 'QR extension BLoC (RF-018, RF-038).',
  'qr_extension_model.dart': 'QR extension data models.',
  'qr_extension_datasource.dart': 'QR extension API data source.',
  'qr_extension_repository.dart': 'QR extension repository.',
  'extend_qr_dialog.dart': 'Extend QR validity dialog (RF-018).',
  'visit_authorization_exports.dart': 'Visit authorization module barrel.',
  'visit_authorization_bloc.dart': 'Authorization BLoC (RF-019, RF-020).',
  'authorization_rules.dart': 'Visit authorization business rules.',
  'authorization_validator.dart': 'Authorization validation (RF-019, RF-020).',
  'authorization_model.dart': 'Authorization data models.',
  'authorization_datasource.dart': 'Authorization API data source.',
  'authorization_repository.dart': 'Authorization repository.',
  'autorizaciones_screen.dart': 'Pending authorizations list screen.',
  'authorization_detail_screen.dart': 'Authorization detail screen.',
  'authorization_card_widget.dart': 'Pending authorization card widget.',
  'confirm_authorization_dialog.dart': 'Confirm authorization dialog.',
  'visit_confirmation_exports.dart': 'Visit confirmation module barrel.',
  'visit_confirmation_bloc.dart': 'Visit confirmation BLoC (RF-026).',
  'visit_confirmation_rules.dart': 'Visit confirmation business rules.',
  'confirmation_model.dart': 'Visit confirmation data models.',
  'confirmation_datasource.dart': 'Confirmation API data source.',
  'confirmation_repository.dart': 'Confirmation repository.',
  'visit_confirmation_screen.dart': 'Visit confirmation screen with live updates.',
  'extension_dialog.dart': 'Late arrival extension decision dialog.',
  'visit_request_exports.dart': 'Visit request module barrel.',
  'visit_request_bloc.dart': 'Visit request BLoC (RF-013–RF-015).',
  'consulta_bloc.dart': 'Walk-in consultation visit BLoC (RF-014).',
  'visit_request_validator.dart': 'Visit request business validation.',
  'visit_request_model.dart': 'Visit request and visitor data models.',
  'visit_request_datasource.dart': 'Visit request API data source.',
  'visit_request_repository.dart': 'Visit request repository.',
  'consulta_model.dart': 'Walk-in consultation request model (RF-014).',
  'consulta_datasource.dart': 'Walk-in consultation API data source.',
  'consulta_repository.dart': 'Walk-in consultation repository.',
  'consulta_screen.dart': 'Walk-in consultation registration screen (RF-014).',
  'visit_request_screen.dart': 'New visit request screen (RF-013, RF-014).',
  'mis_solicitudes_screen.dart': 'My visit requests list screen (RF-017).',
  'visit_detail_screen.dart': 'Visit request detail screen (RF-017).',
  'solicitud_card_widget.dart': 'Visit request card without overflow (§7.1.4).',
  'visitante_form_widget.dart': 'Single visitor form widget (RF-013).',
  'visita_actual_card.dart': 'Current visit card for home screen.',
  'solicitante_visita_actual_screen.dart': 'Host current visit screen.',
  'cancel_visit_dialog.dart': 'Cancel visit confirmation dialog (RF-015).',
  'error_usuario_dialog.dart': 'Standard user-facing error dialog (MPF §4.4).',
  'exclusion_visitante_dialog.dart': 'Visitor exclusion list dialog.',
  'cancelacion_solicitud_result.dart': 'Cancel request API result DTO.',
  'cancelacion_visita_rules.dart': 'Cancel/delete visit business rules.',
  'qr_envio_tracker.dart': 'Local QR send counter tracking.',
  'qr_envio_visita_rules.dart': 'QR send section visibility rules.',
  'ventana_tolerancia_rules.dart': 'Visit tolerance window rules.',
  'visita_actual_resolver.dart': 'Resolves current visit for home UI.',
  'solicitud_pre_registro_service.dart': 'Pre-submit validation and exclusion check.',
  'visitante_enriquecimiento.dart': 'Visitor enrichment and exclusion lookup.',
  'visitante_lookup_model.dart': 'Visitor lookup API models.',
  'visitante_lookup_datasource.dart': 'Visitor lookup API data source.',
};

const _sectionCommentReplacements = {
  '// ── Eventos ──────────────────────────────────────────────────────────────────':
      '// ── Events ───────────────────────────────────────────────────────────────────',
  '// ── Eventos que ya existían (sin cambios) ────────────────────────────────────':
      '// ── Existing events (unchanged) ─────────────────────────────────────────────',
  '// ── Eventos nuevos ────────────────────────────────────────────────────────────':
      '// ── New events ───────────────────────────────────────────────────────────────',
  '// ── Estados ──────────────────────────────────────────────────────────────────':
      '// ── States ───────────────────────────────────────────────────────────────────',
  '// ── Estados que ya existían (sin cambios) ────────────────────────────────────':
      '// ── Existing states (unchanged) ─────────────────────────────────────────────',
  '// ── Estados nuevos ────────────────────────────────────────────────────────────':
      '// ── New states ───────────────────────────────────────────────────────────────',
  '// ── Constantes de canal Android ───────────────────────────────────────────────':
      '// ── Android channel constants ────────────────────────────────────────────────',
  '// ── Handler de background (debe ser top-level) ────────────────────────────────':
      '// ── Background handler (must be top-level) ───────────────────────────────────',
};

Map<String, String> _docReplacements() => {
  '/// Primer envío + hasta [AppConfig.maxReenviosQr] reenvíos (alineado con backend).':
      '/// First send plus up to [AppConfig.maxReenviosQr] resends (aligned with backend).',
  '/// Inicia el polling periódico (llama a la API cada [intervalo]).':
      '/// Starts periodic polling (calls the API every [intervalo]).',
  '/// Detiene el polling (ej. al cerrar sesión).':
      '/// Stops polling (e.g. on logout).',
  '/// Igual que [MarcarComoLeida] pero también persiste en el backend.':
      '/// Same as [MarcarComoLeida] but also persists on the backend.',
  '/// Marca todas las notificaciones como leídas en backend y estado local.':
      '/// Marks all notifications as read on backend and local state.',
  '/// El anfitrión autoriza la extensión del QR de la solicitud [idSolicitud].':
      '/// Host authorizes QR extension for request [idSolicitud].',
  '/// Evento interno del timer — no usar desde la UI.':
      '/// Internal timer event — do not use from the UI.',
  '/// Se emite cuando el polling detecta una notificación nueva de tipo':
      '/// Emitted when polling detects a new notification of type',
  '/// Alias original — conservado para no romper pantallas existentes.':
      '/// Original alias kept for backward compatibility with existing screens.',
  '/// Resultado de [AutorizarExtensionQr].':
      '/// Result of [AutorizarExtensionQr].',
  '/// Estado local en memoria (igual que v1).':
      '/// In-memory local state (same as v1).',
  '/// IDs ya procesados — evita tratar notificaciones existentes como nuevas.':
      '/// Already processed IDs — avoids treating existing notifications as new.',
  '/// Descarga notificaciones y emite [NuevaNotificacionRecibida] si hay':
      '/// Fetches notifications and emits [NuevaNotificacionRecibida] if there is',
  '/// alguna accionable nueva, o [NotificacionesLoaded] en caso contrario.':
      '/// any new actionable item, otherwise [NotificacionesLoaded].',
  '/// Nunca emite [NotificationLoading] para no interrumpir la UI.':
      '/// Never emits [NotificationLoading] to avoid disrupting the UI.',
  '/// Si /escanear validó QR y visitante pero falló al persistir, registra':
      '/// When /escanear validated QR and visitor but persist failed, records',
  '/// por la ruta dedicada (/entrada o /salida) sin repetir validaciones.':
      '/// via dedicated route (/entrada or /salida) without re-validating.',
  '/// Visita actual en Home: solo cuando ya inició la ventana (tolerancia antes).':
      '/// Current visit on Home: only after tolerance-before window started.',
  '/// Lee teléfono/área de claves dedicadas; si faltan, restaura desde [AuthModel] guardado.':
      '/// Reads phone/area from dedicated keys; restores from saved [AuthModel] if missing.',
  '/// Muestra el motivo de cierre; la navegación la hace [main.dart] de forma global.':
      '/// Shows close reason; navigation is handled globally by [main.dart].',
  '/// Título principal cuando el acceso fue concedido.':
      '/// Main title when access was granted.',
  '/// Subtítulo bajo el título (acceso permitido / detalle evento).':
      '/// Subtitle below title (access allowed / event detail).',
  '/// Valida que la solicitud permita envío de QR (no el estado del registro QR).':
      '/// Validates that the request allows QR send (not QR record state).',
  '/// Total de envíos permitidos (1 inicial + reenvíos).':
      '/// Total allowed sends (1 initial + resends).',
  '/// Entrada al campus registrada y aún no confirma llegada al encuentro.':
      '/// Campus entry recorded and meeting arrival not yet confirmed.',
  '/// Llegada al encuentro registrada y aún no confirma salida hacia campus.':
      '/// Meeting arrival recorded and campus exit not yet confirmed.',
  '/// Inicio: visita de hoy en curso (autorizada / en camino / en institución…).':
      '/// Start: today visit in progress (authorized / en route / on campus…).',
  '/// Carga todas las páginas (útil para polling y badge).':
      '/// Loads all pages (used for polling and badge).',
  '/// Par título/detalle para mostrar en diálogos o SnackBars.':
      '/// Title/detail pair for dialogs or SnackBars.',
  '/// Transforma excepciones técnicas en mensajes aptos para el usuario final.':
      '/// Maps technical exceptions to end-user friendly messages.',
  '/// Máximo de caracteres del título (MPF-OMEGA-05 §4.4).':
      '/// Maximum title length (MPF-OMEGA-05 §4.4).',
  '/// Máximo de caracteres del subtexto (MPF-OMEGA-05 §4.4).':
      '/// Maximum detail length (MPF-OMEGA-05 §4.4).',
  '/// Convierte una [AppException] en mensaje de UI normalizado.':
      '/// Converts an [AppException] into a normalized UI message.',
  '/// Convierte texto crudo o tipado en mensaje de UI sin tecnicismos.':
      '/// Converts raw or typed text into a non-technical UI message.',
  '/// Utilidad para Blocs (ViewModel): registro técnico y mensaje UX.':
      '/// BLoC helper: technical logging and UX message.',
  '/// Obtiene el detalle para emitir en estado de error (sin tecnicismos).':
      '/// Gets detail text for error state (no technical jargon).',
  '/// Registra el fallo con nivel adecuado (MPF §6.3.5 + §6.6).':
      '/// Logs failure at the appropriate level (MPF §6.3.5 + §6.6).',
  '/// Excepción base del sistema con módulo y código opcional.':
      '/// Base system exception with optional module and code.',
  '/// Fallo de red o conectividad (timeout, sin conexión, DNS).':
      '/// Network or connectivity failure (timeout, offline, DNS).',
  '/// Credenciales inválidas o token rechazado (HTTP 401).':
      '/// Invalid credentials or rejected token (HTTP 401).',
  '/// Acceso prohibido (HTTP 403).':
      '/// Forbidden access (HTTP 403).',
  '/// Recurso no encontrado (HTTP 404).':
      '/// Resource not found (HTTP 404).',
  '/// Error del servidor (HTTP 5xx).':
      '/// Server error (HTTP 5xx).',
  '/// Regla de negocio o validación de datos (cliente o 400/422).':
      '/// Business rule or data validation error (client or 400/422).',
  '/// Tiempo de espera agotado en la petición HTTP.':
      '/// HTTP request timeout.',
  '/// Sesión cerrada por inactividad (vigilante).':
      '/// Session closed due to inactivity (security guard).',
  '/// Cuenta bloqueada por intentos fallidos.':
      '/// Account blocked after failed attempts.',
  '/// Código QR con formato no válido para el sistema.':
      '/// QR code format invalid for the system.',
  '/// Visitante en lista de exclusión (acceso denegado).':
      '/// Visitor on exclusion list (access denied).',
  '/// Solo en depuración: cuerpos HTTP, payloads extensos.':
      '/// Debug only: HTTP bodies and large payloads.',
  '/// INFO de depuración (no se escribe en release).':
      '/// Debug INFO (not written in release builds).',
  '/// Oculta tokens, correos y teléfonos antes de escribir el log.':
      '/// Redacts tokens, emails, and phones before logging.',
  '/// Ejecuta una operación de datasource y traduce fallos a [AppException].':
      '/// Runs a datasource operation and maps failures to [AppException].',
  '/// Ejecuta [operacion] con registro y mapeo de errores de dominio.':
      '/// Runs [operacion] with logging and domain error mapping.',
  '/// Lectura tolerante de JSON para retrocompatibilidad con respuestas Laravel.':
      '/// Tolerant JSON parsing for Laravel response compatibility.',
  '/// Lee el primer campo no vacío de [claves] en [json].':
      '/// Reads the first non-empty field among [claves] in [json].',
  '/// Convierte [valor] a entero con [porDefecto] si no es parseable.':
      '/// Parses [valor] to int with [porDefecto] if not parseable.',
  '/// Convierte [valor] a entero nullable.':
      '/// Parses [valor] to nullable int.',
  '/// Convierte [valor] a bool (0/1, true/false, si/sí).':
      '/// Parses [valor] to bool (0/1, true/false, yes/no).',
  '/// Convierte [valor] a bool nullable.':
      '/// Parses [valor] to nullable bool.',
  '/// Parsea fecha ISO desde [valor].':
      '/// Parses ISO date from [valor].',
  '/// Acceso corto a cadenas localizadas desde la View (MPF §6.4).':
      '/// Short access to localized strings from the View (MPF §6.4).',
  '/// Cadenas en español para capas sin [BuildContext] (ViewModel/Bloc).':
      '/// Spanish strings for layers without [BuildContext] (ViewModel/BLoC).',
  '/// Deben coincidir con `lib/l10n/app_es.arb`.':
      '/// Must match `lib/l10n/app_es.arb`.',
  '/// Niveles tipográficos institucionales (Montserrat / Inter en [AppTheme]).':
      '/// Institutional typography levels (Montserrat / Inter in [AppTheme]).',
  '/// Nivel 1 — Títulos principales (H1).':
      '/// Level 1 — Main titles (H1).',
  '/// Nivel 2 — Encabezados de sección.':
      '/// Level 2 — Section headings.',
  '/// Nivel 3 — Subtítulos y cuerpo destacado.':
      '/// Level 3 — Subtitles and emphasized body.',
  '/// Nivel 3 — Cuerpo de texto.':
      '/// Level 3 — Body text.',
  '/// Nivel 4 — Labels de formulario.':
      '/// Level 4 — Form labels.',
  '/// Nivel 5 — Mensajes de error y ayuda.':
      '/// Level 5 — Error and help messages.',
  '/// Vista especial: vacío, error o sin conexión.':
      '/// Special state view: empty, error, or offline.',
  '/// Envuelve cada ruta de la app respetando [MediaQuery.viewPadding].':
      '/// Wraps each app route respecting [MediaQuery.viewPadding].',
  '/// Cuerpo de [Scaffold] con área segura; usar cuando no aplica el builder global.':
      '/// [Scaffold] body with safe area; use when global builder does not apply.',
  '/// [Scaffold] estándar: respeta navegación del teléfono y teclado.':
      '/// Standard [Scaffold]: respects phone navigation and keyboard.',
  '/// Valores exactos para `lugar_encuentro` en el API.':
      '/// Exact values for API `lugar_encuentro`.',
  '/// Texto visible en listas y combo (sin "Edificio").':
      '/// Visible label in lists and dropdown (without "Edificio").',
  '/// Lugares permitidos para visita espontánea de consulta (RF-014).':
      '/// Allowed locations for walk-in consultation visits (RF-014).',
  '/// Se invoca cuando un 401 (fuera de /login) invalida la sesión local.':
      '/// Called when 401 (outside /login) invalidates local session.',
  '/// Solicitudes/autorizaciones: `{ message, data: { data: [...], current_page } }`.':
      '/// Requests/authorizations: `{ message, data: { data: [...], current_page } }`.',
  '/// Mensaje legible desde respuestas Laravel (`message` + `errors`).':
      '/// Readable message from Laravel responses (`message` + `errors`).',
  '/// Escaneo de salida (vigilante): normalmente En Tránsito a Salida.':
      '/// Exit scan (guard): usually In Transit to Exit.',
  '/// Excepción: entrada institucional sin pasos intermedios.':
      '/// Exception: institutional entry without intermediate steps.',
  '/// API antigua: canceló sin `correos_enviados` en la respuesta.':
      '/// Legacy API: cancelled without `correos_enviados` in response.',
  '/// Mensaje para SnackBar / diálogo al solicitante.':
      '/// Message for SnackBar / dialog shown to the requester.',
  '/// Acción que acaba de registrarse (entrada / salida); viene del API.':
      '/// Action just recorded (entry / exit); from API.',
  '/// Solo borra almacenamiento local (p. ej. tras 401 ya limpiado por ApiClient).':
      '/// Clears local storage only (e.g. after 401 already cleared by ApiClient).',
  '/// Llama UNA SOLA VEZ al hacer login. Fija inicio de jornada.':
      '/// Called ONCE on login. Sets shift start time.',
  '/// Reinicia el contador de INACTIVIDAD (no afecta el límite de jornada).':
      '/// Resets INACTIVITY counter (does not affect shift limit).',
  '/// Evalúa inactividad primero, luego jornada.':
      '/// Evaluates inactivity first, then shift duration.',
  '/// Visitas de hoy solo para solicitante (no en home de vigilante).':
      '/// Today visits widget only for requester (not guard home).',
  '/// Mismo criterio que el polling en main: vigilante puro no usa notificaciones.':
      '/// Same rule as main polling: pure guard role skips notifications.',
  '/// Valida teléfono (10 dígitos) y área del vigilante.':
      '/// Validates phone (10 digits) and guard area.',
  '/// Orden ascendente por hora programada; oculta no-show solo en UI vigilante.':
      '/// Ascending by scheduled time; hides no-show only on guard UI.',
  '/// Pasó la hora programada sin entrada; solo oculta autorizadas sin check-in.':
      '/// Past scheduled time without entry; hides authorized without check-in only.',
  '/// Escanea un código QR para validar el acceso.':
      '/// Scans a QR code to validate access.',
  '/// Registro manual: misma ruta que escanear con código VIS-XXXX-XXXX.':
      '/// Manual entry: same route as scan with VIS-XXXX-XXXX code.',
  '/// Obtiene la lista de visitas programadas para el día de hoy.':
      '/// Fetches today scheduled visits list.',
  '/// Confirma la entrada de una visita ya validada.':
      '/// Confirms entry for an already validated visit.',
  '/// Confirma la salida de una visita ya validada.':
      '/// Confirms exit for an already validated visit.',
  '/// Notifica al anfitrión que el visitante llegó fuera de horario.':
      '/// Notifies host that visitor arrived outside scheduled time.',
  '/// Resultado de revisión previa al envío.':
      '/// Pre-submit review result.',
  '/// Valida formato, duplicados y lista de exclusión (API lookup).':
      '/// Validates format, duplicates, and exclusion list (API lookup).',
  '/// Repositorio de solicitudes — traduce errores técnicos a dominio.':
      '/// Visit request repository — maps technical errors to domain.',
  '/// Primera visita de la lista ordenada (la más próxima por ocurrir).':
      '/// First visit in sorted list (soonest to occur).',
  '/// Visitas de hoy relevantes; prioriza las que están por suceder.':
      '/// Relevant today visits; prioritizes upcoming ones.',
  '/// No mostrar si ya salió de la institución o la visita finalizó.':
      '/// Hide if already left campus or visit finished.',
  '/// Solo visitas dentro de la ventana de acceso (o ya en flujo en campus).':
      '/// Only visits within access window (or already in campus flow).',
  '/// Futuras primero (más cercanas), luego en curso, al final las que ya pasaron hoy.':
      '/// Upcoming first (nearest), then in progress, then past today.',
  '/// `cancelar` o `eliminar` según API / reglas locales.':
      '/// `cancelar` or `eliminar` per API / local rules.',
  '/// Si es true, muestra un aviso cuando no hay visita activa hoy.':
      '/// When true, shows notice when there is no active visit today.',
  '/// Evento para registrar explícitamente la entrada de la visita':
      '/// Event to explicitly register visit entry',
  '/// Evento para registrar explícitamente la salida de la visita':
      '/// Event to explicitly register visit exit',
  '/// Estado emitido cuando el backend procesa exitosamente la entrada o la salida':
      '/// State emitted when backend successfully processes entry or exit',
  '/// Muestra el diálogo y devuelve [true] si el anfitrión autorizó, [false] si':
      '/// Shows dialog and returns [true] if host authorized, [false] if',
  '/// denegó, o [null] si cerró sin decidir.':
      '/// denied, or [null] if dismissed without decision.',
  '/// true si el día del encuentro ya pasó (comparación por calendario local).':
      '/// true if meeting day has passed (local calendar comparison).',
  '/// Muestra la sección de envío QR: visita vigente en el día y estado permitido.':
      '/// Shows QR send section: visit valid today and allowed status.',
  '/// Extrae los 8 caracteres alfanuméricos del código VIS-XXXX-XXXX.':
      '/// Extracts 8 alphanumeric chars from VIS-XXXX-XXXX code.',
  '/// El backend ya resolvió id_qr y datos del visitante; solo falló el guardado.':
      '/// Backend already resolved id_qr and visitor data; only persist failed.',
  '/// Sesión activa y dentro de los límites.':
      '/// Active session within limits.',
  '/// Pasaron más de [AppConfig.minutosInactividad] min sin actividad.':
      '/// More than [AppConfig.minutosInactividad] minutes without activity.',
  '/// Pasaron más de [AppConfig.horasJornadaLaboral] horas desde el inicio.':
      '/// More than [AppConfig.horasJornadaLaboral] hours since start.',
  '/// No hay datos de sesión guardados.':
      '/// No saved session data.',
  '/// true solo cuando la sesión está activa.':
      '/// true only when session is active.',
  '/// Mensaje legible para mostrar al vigilante en el SnackBar.':
      '/// Readable message for security guard SnackBar.',
  '/// Resultado del enriquecimiento de visitantes (exclusión detectada).':
      '/// Visitor enrichment result (exclusion detected).',
  '/// Indica si al menos un visitante está en lista de exclusión.':
      '/// Whether at least one visitor is on the exclusion list.',
  '/// Consulta la API por correo y detecta lista de exclusión antes de enviar.':
      '/// Looks up email via API and detects exclusion before submit.',
  '/// Procesa la lista y devuelve visitantes con nombres excluidos detectados.':
      '/// Processes list and returns visitors with detected excluded names.',
  '/// Devuelve solo los nombres en lista de exclusión (atajo estático).':
      '/// Returns only names on exclusion list (static shortcut).',
  '/// Alias retrocompatible — preferir [VisitanteEnriquecimientoService].':
      '/// Backward-compatible alias — prefer [VisitanteEnriquecimientoService].',
  '/// Reenvía al servicio actual (código que llamaba el método estático).':
      '/// Forwards to current service (code that called static method).',
  '/// Ya puede mostrarse en Home: dentro de ventana o flujo activo (campus/encuentro).':
      '/// May show on Home: within window or active flow (campus/meeting).',
  '/// Icono representativo según el tipo de notificación':
      '/// Representative icon by notification type',
  '/// Indica si tiene enlace a solicitud o pantalla de visita (como en Laravel web).':
      '/// Whether it links to request or visit screen (as in Laravel web).',
  '/// Etiqueta del enlace según tipo (alineado con notificaciones/index.blade.php).':
      '/// Link label by type (aligned with notificaciones/index.blade.php).',
  '/// Recupera el teléfono almacenado localmente e inicia la carga de datos en el BLOC':
      '/// Loads locally stored phone and starts BLoC data load',
  '/// Invoca la recarga de información utilizando el teléfono en memoria':
      '/// Reloads data using phone kept in memory',
  '/// Folio de la visita que generó la última notificación (para resaltado)':
      '/// Folio of visit that triggered last notification (for highlight)',
  '/// Etiqueta para la lista "Visitas de hoy" del vigilante.':
      '/// Label for the guard "Today visits" list.',
  '/// Llegada al encuentro (solicitante): requiere entrada al campus registrada.':
      '/// Meeting arrival (requester): requires recorded campus entry.',
  '/// Salida del encuentro (solicitante): requiere En Encuentro.':
      '/// Meeting exit (requester): requires En Encuentro state.',
  '/// Solo solicitante y autorizador tienen token Sanctum válido.':
      '/// Only requester and authorizer have a valid Sanctum token.',
  '/// El vigilante guarda \'vigilante-local\' — el endpoint /notificaciones':
      '/// Guard stores \'vigilante-local\' — /notificaciones endpoint',
  '/// requiere auth:sanctum y devuelve 401 con ese token.':
      '/// requires auth:sanctum and returns 401 with that token.',
  '/// false → `baseUrlDev` (emulador: mismo Laravel que la web en :8000).':
      '/// false → `baseUrlDev` (emulator: same Laravel as web on :8000).',
  '/// true  → `baseUrlProd` (ngrok). Debe apuntar a TU `php artisan serve`':
      '/// true  → `baseUrlProd` (ngrok). Must point to YOUR `php artisan serve`',
  '///         en gestion-accesos; si la web local funciona y la app no, el túnel es otro servidor.':
      '///         in gestion-accesos; if local web works but the app does not, the tunnel targets another server.',
};
