// ignore_for_file: avoid_print
// One-off maintenance script — applies MPF-OMEGA-05 §4.1 English file prologues.

import 'dart:io';

const _skipFiles = {
  'lib/l10n/app_localizations.dart',
  'lib/l10n/app_localizations_en.dart',
  'lib/l10n/app_localizations_es.dart',
};

const _projectLine = 'ACC — Access and Visit Management System';
const _createdBy = 'Omega Company Team';
const _reviewedBy = 'Pending QA';
const _changelogEntry =
    'ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)';

void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    print('Run from project root (lib/ not found).');
    exit(1);
  }

  var updated = 0;
  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;

    final normalized = entity.path.replaceAll('\\', '/');
    if (_skipFiles.contains(normalized)) continue;
    if (normalized.contains('apply_omega_prologue')) continue;

    final original = entity.readAsStringSync();
    var body = _stripLeadingPrologue(original);
    body = _stripLegacyInnerBlocks(body);
    final fileName = normalized.split('/').last;
    final description = _inferDescription(normalized, original);
    final createdOn = _extractCreatedOn(original) ?? '30/05/2026';

    final header = _buildHeader(
      fileName: fileName,
      createdOn: createdOn,
      description: description,
    );

    final next = '$header\n\n$body';
    if (next != original) {
      entity.writeAsStringSync(next);
      updated++;
    }
  }

  print('Updated $updated file(s).');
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
// Created by  : $_createdBy
// Reviewed by : $_reviewedBy
// Description : $description
// Changelog   :
//   - $_changelogEntry
// =============================================================================''';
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

String _stripLeadingPrologue(String content) {
  var s = content;
  while (true) {
    final trimmed = s.trimLeft();
    if (!trimmed.startsWith('//')) break;

    final lines = s.split('\n');
    var i = 0;
    while (i < lines.length && lines[i].trim().isEmpty) i++;
    if (i >= lines.length || !lines[i].trim().startsWith('//')) break;

    final first = lines[i].trim();
    final isBlockStart = first.startsWith('// ===');
    final isSpanishLegacy = first.startsWith('// Proyecto') ||
        first.startsWith('// Diálogo') ||
        first.startsWith('// Barrel');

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
    } else if (isSpanishLegacy) {
      while (end < lines.length && lines[end].trim().startsWith('//')) {
        end++;
      }
    } else {
      break;
    }

    while (end < lines.length && lines[end].trim().isEmpty) end++;
    s = lines.sublist(end).join('\n');
  }
  return s.startsWith('\n') ? s.substring(1) : s;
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

String _inferDescription(String path, String original) {
  final fromTag = RegExp(
    r'(?:Description|Descripción)\s*:\s*(.+)',
  ).firstMatch(original);
  if (fromTag != null) {
    return _toEnglishDescription(fromTag.group(1)!.trim());
  }

  final name = path.split('/').last.replaceAll('.dart', '');
  if (path.endsWith('_exports.dart') || path.contains('_exports.dart')) {
    return 'Public barrel exports for the module.';
  }
  if (path.contains('/screens/')) {
    return 'Screen — ${_humanize(name)}.';
  }
  if (path.contains('/widgets/')) {
    return 'Reusable widget — ${_humanize(name)}.';
  }
  if (path.contains('/dialogs/')) {
    return 'Dialog — ${_humanize(name)}.';
  }
  if (path.contains('/bloc/')) {
    return 'BLoC state management — ${_humanize(name)}.';
  }
  if (path.contains('/business/')) {
    return 'Business rules — ${_humanize(name)}.';
  }
  if (path.contains('_repository.dart')) {
    return 'Repository layer — ${_humanize(name)}.';
  }
  if (path.contains('_datasource.dart')) {
    return 'Remote/local data source — ${_humanize(name)}.';
  }
  if (path.contains('_model.dart')) {
    return 'Data model — ${_humanize(name)}.';
  }
  if (path.contains('/data/')) {
    return 'Data layer — ${_humanize(name)}.';
  }
  if (path.contains('/presentation/')) {
    return 'Presentation layer — ${_humanize(name)}.';
  }
  if (path.contains('/core/')) {
    return 'Core shared module — ${_humanize(name)}.';
  }
  if (name == 'main') return 'Application entry point.';
  return 'Module source — ${_humanize(name)}.';
}

String _humanize(String snake) {
  return snake
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

String _toEnglishDescription(String spanish) {
  const map = {
    'Pantalla': 'Screen',
    'Archivo': 'File',
    'Módulo': 'Module',
    'Descripción': 'Description',
    'inicio de sesión': 'user login',
    'solicitud': 'visit request',
    'visitante': 'visitor',
    'vigilante': 'security guard',
    'autorización': 'authorization',
    'notificación': 'notification',
    'acceso': 'access',
    'consulta': 'walk-in consultation visit',
    'Diálogo': 'Dialog',
    'estándar': 'standard',
    'error': 'error',
    'Tarjeta': 'Card',
    'listado': 'listing',
    'detalle': 'detail',
  };
  var out = spanish;
  map.forEach((k, v) => out = out.replaceAll(k, v));
  if (out == spanish && spanish.length > 80) {
    return spanish.substring(0, 77) + '...';
  }
  return out;
}
