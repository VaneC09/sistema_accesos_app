# MPF-OMEGA-05 — Capítulo 6 (completo)

Alineación del proyecto **ACC** (Sistema de Gestión de Accesos) con el manual §6.

## 6.1 Arquitectura MVVM

| Capa manual | Implementación | Ubicación |
|-------------|----------------|-----------|
| Model | DTOs + `fromJson`/`toJson` | `features/*/data/*_model.dart` |
| View | Pantallas y widgets | `features/*/presentation/` |
| ViewModel | BLoC (equivalente documentado) | `features/*/bloc/` |
| Reglas de negocio | Fuera del modelo | `features/*/business/` |

**Flujo API:** `View → Bloc → Repository → Datasource → ApiClient`

## 6.2 Modelos

| Requisito | Estado |
|-----------|--------|
| En `/data/` | OK |
| Null safety | OK |
| Inmutabilidad (`final`) | OK en modelos principales |
| `fromJson` / `toJson` | OK |
| Sin lógica de negocio en modelo | Validación en `business/` |
| Parsing tolerante | `JsonCompat` + alias en `VisitRequestModel` |

### Retrocompatibilidad JSON (visitas)

| Campo nuevo | Alias soportados |
|-------------|------------------|
| `correo` | `correo_personal`, `email` |
| `reenvios_qr` | `reenvios`, `envios_qr` |
| `hora_llegada_area` | `hora_llegada_encuentro` |
| `lugar_encuentro` | `lugar_destino`, `lugarDestino` |
| `en_lista_exclusion` | bool/int/string |
| `estado` | `estado_nombre`, objeto `estado`, `id_estado_solicitud` |

## 6.3 Excepciones

**Ubicación:** `lib/core/errors/app_exceptions.dart`

| Clase | Uso |
|-------|-----|
| `NetworkException` | Sin red, conexión |
| `TimeoutException` | Timeouts |
| `UnauthorizedException` / `ForbiddenException` | 401 / 403 |
| `ValidationException` | Cliente y 400/422 |
| `ServerException` | 5xx |
| `ExclusionListException` | Lista de exclusión |
| `SessionExpiredException` | Inactividad vigilante |

**Por capas:**

- `ApiClient` → traduce Dio/HTTP
- `BaseRepository.ejecutar` → re-lanza `AppException`, envuelve otros en `ServerException`
- `BlocErrorHelper` → log + mensaje UX
- `ErrorMessagePresenter` → título/detalle (60/120 caracteres)
- View → `ErrorUsuarioDialog` (sin stack traces)

## 6.4 Internacionalización

| Artefacto | Ruta |
|-----------|------|
| Config | `l10n.yaml` |
| Plantillas | `lib/l10n/app_en.arb`, `app_es.arb` |
| Generado | `lib/l10n/app_localizations.dart` |
| En View | `context.l10n` (`L10nExtension`) |
| Sin context (Bloc) | `L10nFallback` + `AppStrings` (retrocompat) |

**Locale por defecto:** `es` en `MaterialApp`.

Migración gradual: pantallas nuevas deben usar `context.l10n`; `AppStrings` se mantiene para no romper código existente.

## 6.5 Constantes visuales (`/core/constants` + `/core/theme`)

Los colores y el tema viven en **core** (manual §3 — `constants/` y `theme/`), alineados con **§7.6.2**:

| Token manual | `AppColors` | Hex |
|--------------|-------------|-----|
| Base Surface (Nivel 0) | `baseSurface` | #FFFDFC |
| Surface (Nivel 1) | `surface` | #EBE1DF |
| Subtle Warm | `subtleWarm` | #FAEFED |
| Primary Coral | `primaryCoral` | #F28B66 |
| Heading Sky | `headingSky` | #9ABBC9 |
| Cloud Blue | `cloudBlue` | #D2ECF7 |
| Border Sky (inputs) | `borderSky` | #B2CFDB |
| Success Green | `successGreen` | #10B981 |
| Action Red | `actionRed` | #D77552 |
| Subtle Coral (warning) | `warningOrange` | #FFAE91 |
| Deep Navy | `deepNavy` | #233B54 |
| Heading Dark | `headingDark` | #517399 |
| Texto en botón primario | `onPrimary` | = baseSurface |

**Semántica por estado/acción:** `AppSemanticColors` (`lib/core/theme/app_semantic_colors.dart`).

**Widgets reutilizables:** `StatusBadgeWidget`, `CriticalButtonWidget`, `AppFeedback` (éxito/error/advertencia/info).

**Tema global:** `AppTheme.lightTheme` en `main.dart` — inputs, botones, AppBar, diálogos y cards.

Detalle de pantallas y espaciado: [`MANUAL_SECCION_7.md`](MANUAL_SECCION_7.md).

## 6.6 Cliente HTTP

| Requisito | Implementación |
|-----------|----------------|
| Centralizado | `ApiClient` singleton |
| Timeouts / headers | `AppConfig` |
| Bearer token | Interceptor + `FlutterSecureStorage` |
| Códigos HTTP | `_manejarCodigoHttp` 400/401/403/404/422/5xx |
| 401 sesión | Limpia storage + `onSesionExpirada` |
| Sin HTTP en View | Verificado (grep presentation) |

## 6.7 Logs

| Requisito | Implementación |
|-----------|----------------|
| Centralizado | `AppLogger` |
| Niveles | INFO, WARNING, ERROR, CRITICAL |
| Producción | Sin INFO; `infoDetalle` solo debug |
| Sanitización | Tokens, correos, teléfonos |

## 6.8 Seguridad tokens

| Requisito | Estado |
|-----------|--------|
| `FlutterSecureStorage` | OK |
| Sin tokens en logs | `AppLogger.sanitizar` |
| HTTPS | `AppConfig.baseUrl` |
| Logout limpia claves | `ApiClient._limpiarSesion` |

## Inventario de reglas de negocio

Ver [`INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md`](INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md).

## Comandos

```bash
flutter pub get
flutter gen-l10n
dart analyze lib
```
