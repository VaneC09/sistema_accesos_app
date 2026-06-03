# MPF-OMEGA-05 — Capítulo 7 (Frontend)

Alineación visual y de UX del proyecto **ACC** con el manual §7, sin alterar reglas de negocio ni contratos API.

## 7.1 Distribución de pantalla

### 7.1.1 Atomic spacing

| Token manual | Constante | Valor |
|--------------|-----------|-------|
| space_xs | `AppSpacing.spaceXs` | 8 |
| space_sm | `AppSpacing.spaceSm` | 16 |
| space_md | `AppSpacing.spaceMd` | 24 |
| space_lg | `AppSpacing.spaceLg` | 32 |
| space_xl | `AppSpacing.spaceXl` | 40 |
| space_xxl | `AppSpacing.spaceXxl` | 48 |

Alias retrocompatibles: `xs`, `sm`, `md`, `lg`, `xl`, `xxl`.

**Archivo:** `lib/core/constants/app_spacing.dart`

### 7.1.2 Menú principal (home)

| Requisito | Implementación |
|-----------|----------------|
| Ítem inactivo #595959 | `AppColors.neutralGrey` en títulos de tarjeta |
| Feedback táctil #FAEFED | `InkWell` con `splashColor` / `highlightColor` = `subtleWarm` |
| Área táctil ≥ 48dp | `minHeight: AppSpacing.minTactil` en `_MenuCard` |

**Archivo:** `lib/features/auth/presentation/screens/home_screen.dart`

### 7.1.5 Formularios

| Requisito | Implementación |
|-----------|----------------|
| Scaffold → ScrollView → Form | `AppFormLayoutWidget` |
| Padding externo space_sm | `AppSpacing.paddingPantalla` |
| Separación entre campos space_md | `AppSpacing.separacionCampos` |
| Separación secciones space_lg | `AppSpacing.separacionSecciones` |
| Botones al final, ancho completo | `PrimaryButtonWidget` / `SecondaryButtonWidget` |
| Validación al interactuar | `AutovalidateMode.onUserInteraction` en `AppFormLayoutWidget` y solicitud |
| Teclado sin overflow | `resizeToAvoidBottomInset: true` + scroll |

**Pantallas integradas:**

- `consulta_screen.dart` — layout estándar, banner informativo, `AppFeedback` para validación de edificio
- `visit_request_screen.dart` — autovalidate, espaciado antes del botón
- `visitante_form_widget.dart` — títulos de sección, separación entre campos
- `login_screen.dart` — `AppFormLayoutWidget`, `TextFormField`, validación local, `AppFeedback`
- `vigilante_login_screen.dart` — mismo layout; `DropdownButtonFormField` con `isExpanded`
- `visit_detail_screen.dart` — `AppSectionTitleWidget`, `AppDetailRowWidget`, `PrimaryButtonWidget`, `AppFeedback`
- `mis_solicitudes_screen.dart` + `solicitud_card_widget.dart` — tarjetas sin overflow (ellipsis + `Flexible` en chip estado)

**Widgets:** `app_form_layout_widget.dart`, `app_section_title_widget.dart`, `app_detail_row_widget.dart`

### Overflow en listados (§7.1.4)

Textos largos (tipo de visita, edificio, estado) usan `Expanded` + `TextOverflow.ellipsis` y chip de estado en `Flexible`, conforme al manual para tablas/listas.

### 7.1.5.4 / 7.1.5.8 Inputs

| Requisito | Implementación |
|-----------|----------------|
| Altura mínima 48dp | `AppSpacing.alturaInput` en `InputDecorationTheme.constraints` |
| Bordes OutlineInputBorder | `app_theme.dart` |
| Estados focus/error | Bordes 2px en focus y error |

### 7.1.6 Validación y feedback

| Requisito | Implementación |
|-----------|----------------|
| `FormState.validate()` antes de envío | Sin cambio (flujos existentes) |
| SnackBar flotante | `AppFeedback.exito` / `AppFeedback.error` |
| Diálogo de error UX | `error_usuario_dialog.dart` + área táctil en acciones |
| Bloqueo al enviar | `LoadingWidget` + `PrimaryButtonWidget.cargando` |

## 7.2 Tipografía

| Nivel | Uso | Implementación |
|-------|-----|----------------|
| Encabezados | Títulos de sección | `AppTypography.encabezadoSeccion` |
| Cuerpo | Subtítulos, labels secundarios | `AppTypography.cuerpo` |
| Tema global | Pantallas generales | `AppTheme` + Google Fonts (Montserrat / Inter) |

**Archivo:** `lib/core/theme/app_typography.dart`

## 7.5 Botones (§7.5.1)

| Tipo | Widget | Altura |
|------|--------|--------|
| Primario | `PrimaryButtonWidget` | 52dp (`alturaBoton`) |
| Secundario | `SecondaryButtonWidget` | 52dp |

Tema: `ElevatedButtonTheme` y `OutlinedButtonTheme` en `app_theme.dart`.

## Exportaciones

Barrel `lib/core/core_exports.dart` exporta widgets y tema §7 para uso transversal.

## 7.6 Colores y acciones (§7.6.1–§7.6.2)

| Componente | Implementación |
|------------|----------------|
| Paleta | `AppColors` |
| Mapeo estado visita / feedback | `AppSemanticColors` |
| Badge estado | `StatusBadgeWidget` (Pendiente → Cloud Blue + Deep Navy) |
| Botón crítico | `CriticalButtonWidget` (Action Red) |
| SnackBar | `AppFeedback` (verde éxito, rojo error, coral advertencia) |
| Sin `Colors.*` sueltos | Reemplazados por tokens en presentation |

## Fuera de alcance (fase actual)

- `NavigationBar` / `NavigationRail` adaptativo (la app usa grid en home; no hay navegación inferior institucional).
- `DataTable` / skeletons en listados extensos (pendiente si crece volumen de datos en móvil).
- Migración completa de textos a `.arb` (capítulo 6; `AppStrings` se mantiene en paralelo).

## Verificación

```bash
dart analyze
flutter build apk --debug
```

Tras cambios de tema o espaciado, usar **hot restart** en dispositivo/emulador.

## Compatibilidad funcional

- Catálogo de edificios y regla **solo B / C-2** en consulta: sin cambios (`EdificiosCatalog.esLugarConsultaValido`).
- Exclusión de visitantes, BLoCs, API Laravel: sin cambios en esta sección.
- Mensajes de error y exclusiones: mismos flujos; solo presentación alineada al manual.
