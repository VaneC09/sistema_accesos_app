# Aplicación MPF-OMEGA-05 — Secciones 4 a 5.5

## §4 Estándares de documentación

| Requisito | Estado en proyecto |
|-----------|---------------------|
| Prólogo OMEGA (Company, Project, File, fechas, Changelog) | Plantilla `OmegaPrologue`; aplicado en archivos `core/errors`, `core/utils`, servicios clave |
| Comentarios `///` en clases/métodos públicos | `app_exceptions`, `JsonCompat`, `BlocErrorHelper`, `ErrorMessagePresenter`, validadores |
| UX Writing errores (60/120 chars, sin HTTP) | `ErrorMessagePresenter._aplicarLimitesUx` |
| SemVer + CHANGELOG | `pubspec.yaml` 1.1.0+2, `CHANGELOG.md` |
| TODO/FIXME con autor | Usar `// TODO: [Nombre] — descripción` |

## §5 Estructuras de control

| Requisito | Estado |
|-----------|--------|
| Llaves obligatorias en `if`/`for` | Cumplido en código revisado |
| `for-in` / `map`/`where` vs bucles manuales | `VisitanteEnriquecimientoService` con guard clauses |
| Early return | `BlocErrorHelper`, validadores |
| Anidamiento ≤ 3 niveles | Revisar en pantallas grandes (pendiente gradual) |
| `ListView.builder` para listas dinámicas | Pantallas de solicitudes, notificaciones |

## §5.5 Funciones y clases — sufijos

| Sufijo | Ejemplos en ACC |
|--------|-----------------|
| Service | `SolicitudPreRegistroService`, `VisitanteEnriquecimientoService` |
| Model | `VisitRequestModel`, `VisitanteLookupModel` |
| Validator | `CorreoVisitanteValidator`, `AuthValidator` |
| Exception | `ValidationException`, `NetworkException` |
| Helper | `BlocErrorHelper`, `ApiResponseHelper` |
| Screen / Widget / Dialog | `VisitRequestScreen`, `VisitanteFormWidget` |
| Repository / Datasource | `VisitRequestRepository`, `AccessDatasource` |
| Bloc | Equivalente ViewModel (documentado en alineación) |

### Retrocompatibilidad

- `VisitanteEnriquecimiento` → typedef `@Deprecated` hacia `VisitanteEnriquecimientoService`
- JSON: `JsonCompat` + alias en modelos (`correo_personal`, `en_lista_exclusion`, etc.)

## Inventario de reglas

Ver [`INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md`](INVENTARIO_REGLAS_NEGOCIO_Y_FLUJOS.md).
