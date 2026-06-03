// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : l10n_extension.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Short access to localized strings (MPF §6.4).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Short access to localized strings from the View (MPF §6.4).
extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
