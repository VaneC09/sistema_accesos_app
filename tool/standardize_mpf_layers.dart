// ignore_for_file: avoid_print
// Applies MPF-OMEGA-05 §4.1 prologue + English comments to business/catalog/config/constants/data.

import 'dart:io';

const _layers = ['/business/', '/catalog/', '/config/', '/constants/', '/data/'];
const _skip = {'lib/l10n/app_localizations.dart'};
const _changelog =
    'ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)';
const _projectLine = 'ACC — Access and Visit Management System';

void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    print('Run from project root.');
    exit(1);
  }

  var updated = 0;
  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (_skip.contains(path)) continue;
    if (!_layers.any(path.contains)) continue;

    final original = entity.readAsStringSync();
    var content = _stripLeadingPrologue(original);
    content = _stripLegacyInnerBlocks(content);
    content = _translateContent(content);

    final fileName = path.split('/').last;
    final description = _descriptionFor(path, original);
    final createdOn = _extractCreatedOn(original) ?? '30/05/2026';
    final header = _buildHeader(
      fileName: fileName,
      createdOn: createdOn,
      description: description,
    );

    final next = '$header\n\n$content';
    if (next != original) {
      entity.writeAsStringSync(next);
      updated++;
    }
  }

  print('Standardized $updated file(s) under business/catalog/config/constants/data.');
}

String _buildHeader({
  required String fileName,
  required String createdOn,
  required String description,
}) {
  return '''// =============================================================================
// Company     : OMEGA
// Project     : $_projectLine
// File        : $fileName
// Created on  : $createdOn
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : $description
// Changelog   :
//   - $_changelog
// =============================================================================''';
}

String _stripLeadingPrologue(String content) {
  var s = content;
  while (true) {
    final lines = s.split('\n');
    var i = 0;
    while (i < lines.length && lines[i].trim().isEmpty) i++;
    if (i >= lines.length || !lines[i].trim().startsWith('//')) break;

    final first = lines[i].trim();
    final isBlockStart = first.startsWith('// ===');
    final isSpanishLegacy = first.startsWith('// Proyecto') ||
        first.startsWith('// Diálogo') ||
        first.startsWith('// Barrel') ||
        first.startsWith('// Resultado');

    if (!isBlockStart && !isSpanishLegacy) break;

    var end = i;
    if (isBlockStart) {
      while (end < lines.length) {
        if (lines[end].contains('====') && end > i) {
          end++;
          break;
        }
        end++;
      }
    } else {
      while (end < lines.length && lines[end].trim().startsWith('//')) {
        end++;
      }
    }
    while (end < lines.length && lines[end].trim().isEmpty) end++;
    s = lines.sublist(end).join('\n');
  }
  return s.startsWith('\n') ? s.substring(1) : s;
}

String _stripLegacyInnerBlocks(String content) {
  return content.replaceAll(
    RegExp(
      r'///? ={10,}[^\n]*\n(?://[^\n]*\n)*///? ={10,}[^\n]*\n+',
      multiLine: true,
    ),
    '',
  );
}

String? _extractCreatedOn(String content) {
  final match = RegExp(
    r'Created on\s*:\s*(\d{2}/\d{2}/\d{4})|Fecha\s*:\s*(\d{4}-\d{2}-\d{2})',
  ).firstMatch(content);
  if (match == null) return null;
  if (match.group(1) != null) return match.group(1);
  final iso = match.group(2)!;
  final p = iso.split('-');
  return '${p[2]}/${p[1]}/${p[0]}';
}

String _descriptionFor(String path, String original) {
  final fromTag = RegExp(r'(?:Description|Descripción)\s*:\s*(.+)')
      .firstMatch(original);
  if (fromTag != null) {
    return fromTag.group(1)!.trim();
  }

  final name = path.split('/').last;
  const map = {
    'access_flow_states.dart': 'Visit access state flow constants.',
    'buildings_catalog.dart': 'Building catalog for meeting locations.',
    'app_config.dart': 'Global application configuration (MPF §6.5).',
    'app_routers.dart': 'Centralized app routes (MPF §6.5).',
    'app_colors.dart': 'Institutional OMEGA color palette (MPF §7.7.1).',
    'app_spacing.dart': 'Layout spacing and radius tokens (MPF §7).',
    'app_strings.dart': 'Centralized UI strings in Spanish (MPF §6.4).',
    'base_repository.dart': 'Base repository with error mapping.',
    'qr_scan_mensajes.dart': 'UX copy helpers for QR scan results.',
    'today_visits_rules.dart': 'Today visits list business rules.',
    'access_registration_handler.dart':
        'Recovery when scan validates but persist fails.',
    'guard_session_context.dart': 'Security guard phone/area session context.',
    'session_state.dart': 'Unified security guard session state enum.',
    'visit_cancellation_result.dart': 'Cancel request API result DTO.',
    'notifications_page.dart': 'Paginated notifications DTO.',
  };
  if (map.containsKey(name)) return map[name]!;

  if (path.contains('/business/')) return 'Business rules — ${_humanize(name)}.';
  if (path.contains('/catalog/')) return 'Catalog — ${_humanize(name)}.';
  if (path.contains('/config/')) return 'App configuration — ${_humanize(name)}.';
  if (path.contains('/constants/')) return 'App constants — ${_humanize(name)}.';
  if (path.contains('_repository.dart')) {
    return 'Repository layer — ${_humanize(name)}.';
  }
  if (path.contains('_datasource.dart')) {
    return 'Remote data source — ${_humanize(name)}.';
  }
  if (path.contains('_model.dart')) return 'Data model — ${_humanize(name)}.';
  if (path.contains('/data/')) return 'Data layer — ${_humanize(name)}.';
  return 'Module source — ${_humanize(name)}.';
}

String _humanize(String snake) {
  return snake
      .replaceAll('.dart', '')
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

String _translateContent(String content) {
  const pairs = {
    // Section headers
    '// ── Solicitudes ───────────────────────────────────────────────────────────':
        '// ── Visit requests ────────────────────────────────────────────────────────',
    '// ── Autorización ──────────────────────────────────────────────────────────':
        '// ── Authorization ─────────────────────────────────────────────────────────',
    '// ── Confirmación de visita ────────────────────────────────────────────────':
        '// ── Visit confirmation ───────────────────────────────────────────────────',
    '// ── Control Fde acceso (vigilante) ─────────────────────────────────────────':
        '// ── Access control (security guard) ───────────────────────────────────────',
    '// ── Errores de auth ───────────────────────────────────────────────────────':
        '// ── Auth errors ───────────────────────────────────────────────────────────',
    '// ── Sesión ────────────────────────────────────────────────────────────────':
        '// ── Session ──────────────────────────────────────────────────────────────',
    '// ── Errores de solicitud ──────────────────────────────────────────────────':
        '// ── Visit request errors ─────────────────────────────────────────────────',
    '// ── Estados de solicitud ──────────────────────────────────────────────────':
        '// ── Visit request states ─────────────────────────────────────────────────',
    '// ── Éxito de solicitud ────────────────────────────────────────────────────':
        '// ── Visit request success ────────────────────────────────────────────────',
    '// ── Control de acceso ─────────────────────────────────────────────────────':
        '// ── Access control ───────────────────────────────────────────────────────',
    '// ── Notificaciones ────────────────────────────────────────────────────────':
        '// ── Notifications ────────────────────────────────────────────────────────',
    '// ── General ───────────────────────────────────────────────────────────────':
        '// ── General ──────────────────────────────────────────────────────────────',
    '// ── Inicio de jornada ─────────────────────────────────────────────────────':
        '// ── Shift start ──────────────────────────────────────────────────────────',
    '// ── Registrar actividad ───────────────────────────────────────────────────':
        '// ── Record activity ───────────────────────────────────────────────────────',
    '// ── Verificar sesión ──────────────────────────────────────────────────────':
        '// ── Verify session ───────────────────────────────────────────────────────',
    '// ── Limpiar ───────────────────────────────────────────────────────────────':
        '// ── Clear ────────────────────────────────────────────────────────────────',
    '// ── Inicializar ───────────────────────────────────────────────────────────':
        '// ── Initialize ───────────────────────────────────────────────────────────',
    '// ── Notificaciones locales ────────────────────────────────────────────────':
        '// ── Local notifications ──────────────────────────────────────────────────',
    '// ── Mostrar notificación local ────────────────────────────────────────────':
        '// ── Show local notification ─────────────────────────────────────────────',
    '// ── Mostrar notificación accionable ───────────────────────────────────────':
        '// ── Show actionable notification ────────────────────────────────────────',
    '// ── Firebase (descomentar cuando esté integrado) ──────────────────────────':
        '// ── Firebase (uncomment when integrated) ────────────────────────────────',
    '// ── Token FCM ─────────────────────────────────────────────────────────────':
        '// ── FCM token ────────────────────────────────────────────────────────────',
    '// ── Helper ────────────────────────────────────────────────────────────────':
        '// ── Helper ────────────────────────────────────────────────────────────────',
    '// ── Helpers de icono y color para usar en la UI ───────────────────────────':
        '// ── Icon and color helpers for UI ────────────────────────────────────────',
    // Line comments
    '// Sesión vigilante': '// Security guard session',
    '// Claves exclusivas del vigilante (teléfono y área para incluir en peticiones)':
        '// Security guard-only keys (phone and area for API payloads)',
    '// Determina el rol según datos del SAM — SIN CAMBIOS':
        '// Resolves role from SAM data — unchanged',
    '// ID del departamento de Recursos Materiales en el SAM':
        '// Materials department ID in SAM',
    '// Login vigilante — el servidor solo valida formato, no busca en BD':
        '// Guard login — server validates format only, no DB lookup',
    '// El vigilante no tiene sesión en backend — solo el empleado':
        '// Guard has no backend session — employee only',
    '// Confirmar salida del área — RF-052':
        '// Confirm meeting-area exit — RF-052',
    '// Obtener visitas activas del anfitrión':
        '// Fetch host active visits',
    '// Login vigilante — guarda teléfono y área localmente, NO llama logout en backend':
        '// Guard login — saves phone/area locally, does NOT call backend logout',
    '// Guardar teléfono y área por separado para incluirlos en peticiones':
        '// Store phone and area separately for API payloads',
    '// Solo el empleado tiene sesión Sanctum — el vigilante no':
        '// Only employee has Sanctum session — not the guard',
    '// Para empleados adicionalmente verificamos que el token exista':
        '// For employees also verify token exists',
    '// Resultado de POST /solicitudes/{id}/cancelar (alineado con web / Laravel API).':
        '// Result of POST /solicitudes/{id}/cancelar (aligned with web / Laravel API).',
    '// Valida que se pueda reenviar el QR':
        '// Validates that QR resend is allowed',
    '// Valida nombre del visitante':
        '// Validates visitor name',
    '// Valida correo del visitante (personal, no institucional)':
        '// Validates visitor personal email (not institutional)',
    '// Valida que no haya correos duplicados en grupo':
        '// Validates no duplicate emails in group',
    '// Valida fecha de visita no sea pasada':
        '// Validates visit date is not in the past',
    '// Valida campos completos de solicitud':
        '// Validates complete visit request fields',
    '// Eso NO es el tipo real de visita para móvil.':
        '// That is NOT the real visit type for mobile.',
    '// Por eso se usa id_tipo_solicitud.':
        '// Therefore id_tipo_solicitud is used.',
    '// Obtener QR de una solicitud autorizada':
        '// Fetch QR for an authorized request',
    '// Enviar QR por correo':
        '// Send QR by email',
    '// Reenviar QR':
        '// Resend QR',
    '// 2. MODELO: VISITA DEL DÍA':
        '// 2. MODEL: TODAY VISIT',
    '// 3. MODELO: REGISTRO MANUAL':
        '// 3. MODEL: MANUAL ENTRY',
    '// Importa Firebase solo si está disponible en el proyecto.':
        '// Import Firebase only when available in the project.',
    '// Si aún no está integrado, deja los bloques TODO y usa el polling del Bloc.':
        '// If not integrated yet, keep TODO blocks and use BLoC polling.',
    '// Callback invocado cuando el usuario toca una notificación local/push.':
        '// Callback when user taps a local/push notification.',
    '// La UI escucha esto para navegar a la pantalla correcta.':
        '// UI listens to navigate to the correct screen.',
    '// Callback invocado cuando llega una notificación en primer plano.':
        '// Callback when a foreground notification arrives.',
    '// TODO: descomentar cuando Firebase esté integrado':
        '// TODO: uncomment when Firebase is integrated',
    '// La capa de UI usará este callback para navegar':
        '// UI layer uses this callback to navigate',
    '// Método de conveniencia para los dos tipos clave del sistema.':
        '// Convenience method for the two key system notification types.',
    '// Campos exclusivos del vigilante':
        '// Security guard-only fields',
    '// Mapeo explícito a columnas NOT NULL del backend':
        '// Explicit mapping to backend NOT NULL columns',
    '// Extender vigencia del QR':
        '// Extend QR validity',
    '// Si en Laravel no existe "Rechazada" y manejan ese caso como "Cancelada",':
        '// If Laravel has no "Rechazada" and treats it as "Cancelada",',
    '/// Data: propaga [AppException] del cliente HTTP.':
        '/// Data layer: propagates [AppException] from HTTP client.',
    '/// Repository: convierte errores no clasificados en [ServerException].':
        '/// Repository: maps unclassified errors to [ServerException].',
    '/// Visible label in lists and dropdown (without "Edificio").':
        '/// Visible label in lists and dropdown (without building prefix).',
  };

  var out = content;
  for (final e in pairs.entries) {
    out = out.replaceAll(e.key, e.value);
  }
  return out;
}
