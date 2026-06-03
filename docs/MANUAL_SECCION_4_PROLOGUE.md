# MPF-OMEGA-05 — §4 File prologue (English)

Every hand-written Dart file under `lib/` (except generated l10n) must start with:

```
// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : <filename>.dart
// Created on  : dd/mm/yyyy
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : <short English summary>
// Changelog   :
//   - ACC-xxx | dd/mm/yyyy | Author | Change summary
// =============================================================================
```

## Excluded (generated)

- `lib/l10n/app_localizations*.dart` — produced by `flutter gen-l10n`

## Maintenance tool

From project root:

```bash
dart run tool/apply_omega_prologue.dart
```

Use when adding new modules so headers stay consistent. UI strings remain in Spanish via `AppStrings` / `.arb`.

## Code comments (§4)

- File prologue and `///` documentation: **English**
- Line/block comments in source: **English** (run `dart run tool/translate_doc_comments.dart` after bulk updates)
- User-visible text: Spanish (i18n), unchanged

## Maintenance scripts

| Script | Purpose |
|--------|---------|
| `tool/apply_omega_prologue.dart` | Apply standard file header |
| `tool/translate_doc_comments.dart` | Translate `///` comments and `Description` lines |

## Reference

- Template helper: `lib/core/documentation/omega_prologue.dart`
- Barrel: `lib/core/core_exports.dart`
