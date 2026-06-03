# Alineación MPF-OMEGA-05 — Sistema de Gestión de Accesos (Flutter)

Manual de referencia: **MPF-OMEGA-05 v1.1** (programación Flutter institucional).  
Este documento cruza el manual con el código en `lib/` y el backend Laravel.

## 1. Alcance del manual

El manual define **estándares de ingeniería** (MVVM, HTTP, formularios, i18n, mensajes de error, espaciado), no el catálogo completo de RF del negocio de visitas. Las reglas de dominio viven en:

- `lib/features/*/business/`
- `lib/core/business/flujo_acceso_estados.dart`
- Backend `gestion-accesos` (Laravel)

## 2. Arquitectura (manual §6.1 vs proyecto)

| Manual (MVVM) | Proyecto actual | Estado |
|---------------|-----------------|--------|
| View | `presentation/screens`, `widgets` | OK |
| ViewModel | `bloc/` (BLoC) | OK — equivalente aceptado en manual §2.4 |
| Model | `data/*_model.dart` | OK |
| Reglas de negocio fuera del modelo | `business/` | OK |
| View sin llamadas HTTP | Datasource → Repository → Bloc | OK |

Flujo API obligatorio (manual §6.5.3):  
`View → Bloc → Repository → Datasource → ApiClient`

## 3. Reglas de negocio por módulo

### Autenticación (RF-009–012)

| Regla | Implementación |
|-------|----------------|
| Correo institucional `@toluca.tecnm.mx` | `auth_validator.dart` |
| Vigilante: 10 dígitos + área | `auth_validator.dart` |
| Sesión vigilante 30 min / 7 h jornada | `auth_session_service.dart`, `AppConfig` |
| Token en almacenamiento seguro | `FlutterSecureStorage` |
| 401 → cierre de sesión | `api_client.dart` |

### Solicitud de visita (RF-013–015)

| Regla | Implementación |
|-------|----------------|
| Campos obligatorios, fecha no pasada | `visit_request_validator.dart` |
| Correo personal (no institucional) | `CorreoVisitanteValidator` + `visit_request_validator` |
| Sin correos duplicados (grupal) | `visit_request_validator` |
| Edificio solo catálogo | `EdificiosCatalog` + formulario |
| **Lista de exclusión antes de enviar** | `SolicitudPreRegistroService` + API lookup |
| Cancelar vs eliminar por estado | `cancelacion_visita_rules.dart` |
| Envío QR máx. reenvíos | `qr_envio_tracker.dart`, `qr_envio_visita_rules.dart` |

### Autorización (RF-019–020)

| Regla | Implementación |
|-------|----------------|
| Solo estado Pendiente | `authorization_validator.dart` |
| No autorizar propias solicitudes | `authorization_rules.dart` |
| Matriz SAM (mauro, hugo.rm, jmillanf) | `authorization_rules.dart` + backend `config/autorizacion_visita.php` |
| Sin jefe → Mauro / Ana Luisa / Benjamin | Backend `AutorizacionVisitaService` |

### Confirmación visita / anfitrión (RF-026, RF-051–052)

| Regla | Implementación |
|-------|----------------|
| Llegada: entrada campus + En institución | `visit_confirmation_rules.dart` |
| Salida encuentro: En encuentro | `visit_confirmation_rules.dart` |
| Estados 5→6→7→8 | `flujo_acceso_estados.dart` |

### Control de acceso / QR (RF-022, RF-025, RF-039)

| Regla | Implementación |
|-------|----------------|
| Formato QR VIS-/EVT- | `qr_validator.dart` |
| Mensajes vigencia antes/después | Backend + `qr_result_widget` |
| Consulta/evento: solo entrada/salida vigilante | `AccesoQrEscaneoService` (Laravel) |
| Lista de exclusión en escaneo | `ExclusionListException` |
| Visitas hoy: ocultar no-show | `visitas_hoy_rules.dart` |

### Consulta vigilante (RF-014)

| Regla | Implementación |
|-------|----------------|
| Solo edificios B y C-2 | `EdificiosCatalog.valoresConsulta` |
| Exclusión + correo antes de registrar | `SolicitudPreRegistroService` en `consulta_bloc` |
| POST `/vigilante/consulta` | `consulta_datasource.dart` |

### Notificaciones (RF-023)

| Regla | Implementación |
|-------|----------------|
| Polling solicitante/autorizador | `notification_bloc.dart` |
| Sin polling vigilante | `main.dart` |
| Tipos entrada/salida/encuentro/pendiente | `notification_model.dart` |

## 4. Validaciones (manual §7.1.6 + §6.2.6)

- **Estructurales en formulario:** `Form` + `TextFormField` + `validator` (manual §7.1.5).
- **Negocio en cliente:** `business/*_validator.dart`, `SolicitudPreRegistroService`.
- **Negocio en servidor:** Laravel (422 con mensaje en `message` / `errors`).
- **Antes de enviar:** `FormState.validate()` en pantallas; bloc repite reglas críticas.

## 5. Retrocompatibilidad API

| Área | Estrategia |
|------|------------|
| JSON bool/int/string | `JsonCompat`, `_parseBool` en modelos |
| Nombres de campos visita | `visit_request_model`: `hora_llegada_encuentro` / `hora_llegada_area`, `reenvios` / `reenvios_qr` |
| Correo visitante | `correo`, `correo_personal`, `email` en `VisitanteModel.fromJson` |
| Estado solicitud | `estado_nombre`, objeto `estado`, o `id_estado_solicitud` |
| Errores Laravel | `ApiResponseHelper.extraerMensajeError` |

## 6. Cambios aplicados en esta alineación

1. `SolicitudPreRegistroService` — exclusión y correo unificados antes de crear solicitud/consulta.
2. `ErrorMessagePresenter` + diálogos — mensajes UX sin tecnicismos (manual §4.4).
3. `ApiResponseHelper.extraerMensajeError` — mensajes 422 legibles.
4. `VisitRequestValidator` — `CorreoVisitanteValidator` alineado con backend.
5. `JsonCompat` — utilidades de parsing tolerante.
6. `BlocErrorHelper` — registro + mensaje usuario en Blocs (§6.3.3–6.3.4).
7. `AppLogger.sanitizar` / `infoDetalle` — logs sin datos sensibles en release (§6.6).
8. `core/core_exports.dart` — barrel file central (§3.5).
9. Inventario completo: [`INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md`](INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md).

## 7. Pendiente / no migrado (por alcance)

- **i18n `.arb` completo** (manual §6.4): el proyecto usa `AppStrings`; migración gradual recomendada.
- **Renombrar Bloc → ViewModel** en nombres de carpetas: no necesario si se documenta equivalencia.
- **Certificate pinning** (manual §6.7): recomendación, no implementado.

## 8. Flujos resumidos

```mermaid
flowchart LR
  subgraph solicitud
    A[Form validate] --> B[Pre-registro exclusión]
    B --> C[Bloc valida]
    C --> D[POST /solicitudes]
  end
  subgraph escaneo
    E[QR válido] --> F[POST /escanear]
    F --> G{tipo}
    G -->|visita| H[Estados anfitrión]
    G -->|consulta/evento| I[Solo registro acceso]
  end
```

---

*Generado para el equipo de desarrollo — revisar con MPF-OMEGA-05 y DE-02 del proyecto de accesos.*
