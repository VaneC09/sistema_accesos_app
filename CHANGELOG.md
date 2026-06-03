# Changelog

Formato basado en [Semantic Versioning](https://semver.org/) — MPF-OMEGA-05 §4.3.

## [1.1.0] - 2026-05-30

### Added

- Inventario de reglas de negocio y flujos (`docs/INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md`).
- `JsonCompat`, `BlocErrorHelper`, `ErrorMessagePresenter` con límites UX (60/120 caracteres).
- `SolicitudPreRegistroService` y validación de exclusión antes de crear solicitud/consulta.
- `core_exports.dart` y plantilla `OmegaPrologue` (§4.1).

### Changed

- `AppLogger` con sanitización de datos sensibles y `infoDetalle` solo en debug.
- Blocs de solicitud/consulta/auth/acceso usan mensajes UX centralizados.
- `VisitanteEnriquecimientoService` (sufijo Service §5.5); alias retrocompatible.

### Fixed

- Imports duplicados en `api_client.dart` y `auth_validator.dart`.
- Validación de correo personal unificada en formularios de visitante.

## [1.0.0] - 2026-05-23

### Added

- Versión inicial: autenticación, solicitudes, autorización, QR, notificaciones.
