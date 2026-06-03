// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : omega_prologue.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Core shared module — Omega Prologue.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

/// Constants and file-header template per MPF-OMEGA-05 §4.1.
class OmegaPrologue {
  OmegaPrologue._();

  static const String company = 'OMEGA';
  static const String projectCode = 'ACC';
  static const String projectName = 'Access and Visit Management System';
  static const String defaultAuthor = 'Omega Company Team';
  static const String defaultReviewer = 'Pending QA';

  /// Builds the prologue block to paste at the top of new source files.
  static String build({
    required String fileName,
    required String createdOn,
    String createdBy = defaultAuthor,
    String reviewedBy = defaultReviewer,
    List<String> changelogEntries = const [],
  }) {
    final entries = changelogEntries.isEmpty
        ? ['  - ACC-000 | $createdOn | $createdBy | Creación inicial']
        : changelogEntries.map((e) => '  - $e').toList();

    return '''
// =============================================================================
// Company     : $company
// Project     : $projectCode — $projectName
// File        : $fileName
// Created on  : $createdOn
// Created by  : $createdBy
// Reviewed by : $reviewedBy
// Changelog   :
${entries.join('\n')}
// =============================================================================
''';
  }
}
