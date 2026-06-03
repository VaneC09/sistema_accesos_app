# Inventario de reglas de negocio, validaciones y flujos

**Proyecto:** Sistema de Gestión de Accesos y Visitas (Flutter)  
**Manual:** MPF-OMEGA-05 v1.1  
**Fecha:** 2026-05-30  

Este documento describe el **código actual** en `lib/`. Para alineación con el manual de estándares, ver también [`MANUAL_MPF_ALINEACION.md`](MANUAL_MPF_ALINEACION.md).

---

## 1. Estructura del proyecto (MPF §2)

| Ruta | Propósito |
|------|-----------|
| `lib/core/config` | `AppConfig`, rutas |
| `lib/core/connection` | `ApiClient` (Dio singleton) |
| `lib/core/constants` | Colores, strings, espaciado |
| `lib/core/errors` | Excepciones, `AppLogger`, `ErrorMessagePresenter` |
| `lib/core/validators` | Validadores transversales (`CorreoVisitanteValidator`) |
| `lib/core/business` | Reglas compartidas (`FlujoAccesoEstados`) |
| `lib/core/utils` | `ApiResponseHelper`, `JsonCompat` |
| `lib/features/*` | Módulos: `business/`, `data/`, `bloc/`, `presentation/` |

**Flujo HTTP obligatorio:** `Screen → Bloc → Repository → Datasource → ApiClient`

---

## 2. Estados del flujo de acceso

**Archivo:** `lib/core/business/flujo_acceso_estados.dart`

| ID | Estado | Uso |
|----|--------|-----|
| 1 | Pendiente | Solicitud creada |
| 2 | Autorizada | QR vigente; puede ingresar |
| 5 | En Institución | Entrada campus (vigilante) |
| 6 | En Encuentro | Anfitrión confirma llegada área |
| 7 | En Tránsito a Salida | Salida del encuentro |
| 8 | Finalizada | Visita cerrada |

**Reglas:** Llegada al encuentro exige `horaLlegadaCampus`; salida del encuentro exige estado 6. Resolución por `id_estado_solicitud` o por nombre (`resolverIdEstado`).

---

## 3. Módulo: Autenticación (`features/auth`)

### Reglas de negocio

| Regla | Archivo |
|-------|---------|
| Login institucional: correo `@toluca.tecnm.mx` | `auth_validator.dart` |
| Vigilante: teléfono 10 dígitos, área obligatoria | `auth_validator.dart` |
| Rol según puesto/departamento SAM | `auth_validator.dart` → `determinarRol` |
| Sesión vigilante: inactividad 30 min, jornada 7 h | `auth_session_service.dart`, `AppConfig` |
| Token en `FlutterSecureStorage` | `auth_repository.dart`, `api_client.dart` |
| 401 fuera de login → limpiar sesión + callback | `api_client.dart` |

### Flujo

1. `LoginScreen` / `VigilanteLoginScreen` → `AuthBloc`
2. `AuthValidator` → `AuthRepository` → `AuthDatasource` → POST login
3. Guardar token y rol; navegar según rol

### Errores y logs

- Bloc: `AppLogger.info/error` en login y errores inesperados
- View: mensajes vía estados del bloc (no HTTP en pantalla)

---

## 4. Módulo: Solicitud de visita (`features/visit_request`)

### Validaciones (cliente)

| Validación | Dónde |
|------------|--------|
| Nombre ≥ 2 caracteres | `visit_request_validator`, formulario |
| Correo personal (no `@tecnm.mx`) | `CorreoVisitanteValidator` |
| Sin correos duplicados (grupal) | `visit_request_validator` |
| Fecha no pasada | `visit_request_validator` |
| Lugar, motivo, tipo, fecha obligatorios | `visit_request_validator` |
| Edificio del catálogo | `EdificiosCatalog` + UI |
| Tolerancia 15 o 30 min | Pantalla (lista fija) |
| **Lista de exclusión antes de POST** | `SolicitudPreRegistroService` + lookup API |

### Pre-registro (exclusión)

1. `VisitRequestBloc` / `ConsultaBloc` llaman `SolicitudPreRegistroService.revisarAntesDeEnviar`
2. Por cada visitante con correo válido → GET `/visitantes/por-correo` (o ruta vigilante)
3. Si `en_lista_exclusion` → `ValidationException` → diálogo `exclusion_visitante_dialog`

### Cancelación / eliminación

**Archivo:** `cancelacion_visita_rules.dart`

- Respeta flags API: `puede_cancelar`, `puede_eliminar`, `accion_gestion`, `visita_no_realizada`
- Estados locales: cancelar en Pendiente/Autorizada; eliminar en Rechazada/Cancelada/Finalizada o fecha pasada

### Envío QR

- `qr_envio_visita_rules.dart`, `qr_envio_tracker.dart`: límite de reenvíos
- Solo en estados permitidos por API

### Flujo nueva solicitud

```
Form.validate() → VisitRequestSubmitted → Validator + PreRegistro
  → Repository.crearSolicitud → Success (folio) / Error
```

### Retrocompatibilidad JSON (`visit_request_model.dart`)

- Correo: `correo` \| `correo_personal` \| `email`
- Horas: `hora_llegada_encuentro` / `hora_llegada_area`
- Reenvíos: `reenvios` / `reenvios_qr`
- Estado: `estado_nombre`, objeto `estado`, o `id_estado_solicitud`
- Booleans API: int/string/bool (`JsonCompat` en lookup)

---

## 5. Módulo: Consulta vigilante (`consulta_screen`, `consulta_bloc`)

| Regla | Implementación |
|-------|----------------|
| Solo edificios B y C-2 | `EdificiosCatalog.valoresConsulta` |
| Tipo solicitud 4, solicitante 0 | Payload en `consulta_datasource` |
| Mismas validaciones de visitante | `SolicitudPreRegistroService` con `usarRutaVigilante: true` |
| POST `/vigilante/consulta` | Repository → Datasource |

---

## 6. Módulo: Autorización (`features/visit_authorization`)

| Regla | Archivo |
|-------|---------|
| Solo estado Pendiente | `authorization_validator.dart` |
| No autorizar solicitud propia | `authorization_rules.dart` |
| Matriz SAM (mauro ↔ hugo.rm, jmillanf, etc.) | `authorization_rules.dart` |
| Sin jefe en SAM → backend notifica Mauro / Ana Luisa / Benjamin | Laravel `AutorizacionVisitaService` |

---

## 7. Módulo: Confirmación anfitrión (`features/visit_confirmation`)

| Regla | Archivo |
|-------|---------|
| Confirmar llegada: requiere entrada campus | `visit_confirmation_rules.dart`, `FlujoAccesoEstados` |
| Confirmar salida encuentro: estado En Encuentro | Idem |
| Transiciones 5→6→7→8 | `flujo_acceso_estados.dart` |

---

## 8. Módulo: Control de acceso / QR (`features/access_control`)

| Regla | Archivo |
|-------|---------|
| Formato VIS-XXXX-XXXX / EVT-XXXX-XXXX | `qr_validator.dart` |
| Mensajes vigencia (antes/después) | `qr_scan_mensajes.dart` + respuesta API |
| Exclusión en escaneo | `ExclusionListException` |
| Consulta/evento: solo registro entrada/salida vigilante | Backend `AccesoQrEscaneoService` |
| Visitas hoy: ocultar no-show | `visitas_hoy_rules.dart` |
| Teléfono vigilante en payload escaneo | `access_datasource` |

### Flujo escaneo

```
QrScannerScreen → AccessControlBloc → AccessRepository
  → POST /escanear → QrResultWidget (mensaje según tipo/rechazo)
```

---

## 9. Módulo: Notificaciones (`features/notifications`)

| Regla | Detalle |
|-------|---------|
| Polling empleado/jefe | `notification_bloc` |
| Sin polling vigilante | `main.dart` |
| Marcar leída / eliminar | API + estado local |
| Extensión QR desde notificación | Delega a `qr_extension` |

---

## 10. Manejo de excepciones (MPF §6.3)

**Ubicación:** `lib/core/errors/app_exceptions.dart`

| Clase | Código | Origen típico |
|-------|--------|----------------|
| `NetworkException` | NET_001 | Sin red, Dio connection |
| `TimeoutException` | NET_408 | Timeouts Dio |
| `UnauthorizedException` | AUTH_401 | HTTP 401 |
| `ForbiddenException` | AUTH_403 | HTTP 403 |
| `NotFoundException` | API_404 | HTTP 404 |
| `ServerException` | SRV_500 | HTTP 5xx |
| `ValidationException` | VAL_001 | Cliente o 400/422 |
| `SessionExpiredException` | AUTH_SESSION | Inactividad vigilante |
| `AccountBlockedException` | AUTH_BLOCKED | Login bloqueado |
| `QrInvalidException` | QR_001 | QR inválido |
| `ExclusionListException` | ACC_001 | Lista de exclusión |

**Por capas:**

- **Datasource/ApiClient:** traduce Dio → `AppException`
- **Repository:** propaga o envuelve con log
- **Bloc:** captura, registra con `BlocErrorHelper`, emite mensaje usuario
- **View:** `ErrorUsuarioDialog` + `ErrorMessagePresenter` (sin stack traces)

---

## 11. Capítulo 6 MPF (completo)

Ver [`MANUAL_SECCION_6_COMPLETO.md`](MANUAL_SECCION_6_COMPLETO.md): MVVM, modelos, excepciones, i18n, HTTP, logs y tokens.

## 12. Logs (MPF §6.6)

**Centralizado:** `AppLogger` (`core/errors/app_logger.dart`)

| Nivel | Uso actual |
|-------|------------|
| INFO | Peticiones HTTP (debug), operaciones exitosas |
| WARNING | Sesión vigilante, exclusión, fallos no críticos |
| ERROR | Fallos de repository/bloc/datasource |
| CRITICAL | Errores no clasificados en `ApiClient` |

**Política:**

- Producción: no se emiten logs INFO
- Texto sanitizado (sin tokens, correos completos, teléfonos en claro)
- Prohibido `print()` en código de negocio (excepción legacy: `phone_resolver` migrado a `AppLogger`)

**Módulos con más registro:** `API_CLIENT`, `ACCESS_DATASOURCE`, `VISIT_REQUEST_BLOC`, `NOTIFICATION_BLOC`, `AUTH_BLOC`

---

## 12. Mensajes al usuario (MPF §4.4)

**Transformación:** `ErrorMessagePresenter` → título ≤60 chars, detalle accionable, sin códigos HTTP.

**Diálogos:** `error_usuario_dialog.dart`, `exclusion_visitante_dialog.dart`

**Strings centralizados:** `AppStrings` (migración futura a `.arb` según §6.4).

---

## 13. Retrocompatibilidad API (resumen)

| Utilidad | Función |
|----------|---------|
| `JsonCompat` | `leerString`, `leerInt`, `leerBool`, `leerFecha` con alias |
| `ApiResponseHelper.extraerMensajeError` | `message`, `errors`, Laravel validation |
| `VisitanteLookupModel` | `existe`, `en_lista_exclusion` multi-tipo |
| Modelos visita | Alias de campos documentados en §4 |

---

## 14. Diagrama de flujos principales

```mermaid
flowchart TB
  subgraph auth [Autenticación]
    L1[Login] --> L2[AuthBloc]
    L2 --> L3[Token seguro]
  end
  subgraph sol [Solicitud]
    S1[Formulario] --> S2[Pre-registro exclusión]
    S2 --> S3[POST solicitudes]
  end
  subgraph aut [Autorización]
    A1[Pendientes] --> A2[Autorizar/Rechazar]
  end
  subgraph acc [Acceso]
    Q1[Escanear QR] --> Q2{tipo}
    Q2 -->|visita| Q3[Estados campus]
    Q2 -->|consulta/evento| Q4[Solo acceso]
  end
  auth --> sol
  sol --> aut
  aut --> acc
```

---

*Mantenimiento: actualizar este inventario cuando se agreguen reglas en `business/` o cambios de contrato API.*
