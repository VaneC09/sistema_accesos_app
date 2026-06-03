// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_strings.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Centralized UI strings (MPF §6.4).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class AppStrings {
  AppStrings._();

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String tituloApp = 'Sistema de Accesos ITT';
  static const String subtituloLogin = 'Ingresa tus credenciales institucionales';
  static const String campoUsuario = 'Usuario institucional';
  static const String hintUsuario = 'usuario@toluca.tecnm.mx';
  static const String campoContrasena = 'Contraseña';
  static const String botonIniciarSesion = 'Iniciar sesión';
  static const String botonAccesoVigilante = 'Acceso para vigilantes';
  static const String tituloVigilante = 'Acceso Vigilante';
  static const String subtituloVigilante = 'Registra tu número y área asignada';
  static const String campoTelefono = 'Número de teléfono';
  static const String hintTelefono = '';
  static const String campoArea = 'Área asignada';
  static const String botonRegistrarAcceso = 'Registrar acceso';

  // ── Auth errors ───────────────────────────────────────────────────────────
  static const String errorCamposVacios =
      'Debe ingresar usuario y contraseña institucional';
  static const String errorCredencialesInvalidas =
      'Credenciales inválidas. Intente nuevamente';
  static const String errorAccesoBloqueado =
      'Acceso bloqueado por múltiples intentos fallidos';
  static const String errorSesionInactiva = 'Sesión cerrada por inactividad';
  static const String errorTokenInvalido =
      'Su sesión ha expirado. Inicie sesión nuevamente';
  static const String errorDominioInvalido =
      'El correo debe ser del dominio @toluca.tecnm.mx';
  static const String errorCamposVigilante =
      'Debe ingresar número de teléfono y área asignada';

  // ── Session ──────────────────────────────────────────────────────────────
  static const String preguntaCerrarSesion = '¿Desea cerrar su sesión?';
  static const String botonCerrarSesion = 'Cerrar sesión';
  static const String botonCancelar = 'Cancelar';
  static const String errorCierreSesion =
      'No fue posible cerrar la sesión. Intente nuevamente';

  // ── Home ──────────────────────────────────────────────────────────────────
  static const String preguntaAccion = '¿Qué deseas hacer?';
  static const String menuNuevaSolicitud = 'Nueva solicitud';
  static const String menuMisSolicitudes = 'Mis solicitudes';
  static const String menuAutorizarVisitas = 'Autorizar visitas';
  static const String menuNotificaciones = 'Notificaciones';
  static const String menuEscanearQr = 'Escanear QR';
  static const String menuVisitasHoy = 'Visitas de hoy';
  static const String menuRegistroManual = 'Registro manual';

  // ── Visit requests ────────────────────────────────────────────────────────
  static const String tituloNuevaSolicitud = 'Nueva solicitud';
  static const String labelTipoVisita = 'Tipo de visita';
  static const String labelVisitaGrupal = 'Visita grupal';
  static const String labelNombreVisitante = 'Nombre del visitante';
  static const String labelCorreoVisitante = 'Correo del visitante';
  static const String labelLugarDestino = 'Lugar destino';
  static const String labelLugarEncuentroEdificio =
      'Lugar de encuentro (edificio)';
  static const String menuVisitaActual = 'Visita actual';
  static const String tituloVisitaActual = 'Visita actual';
  static const String mensajeSinVisitaActivaHoy =
      'No hay visita activa hoy.';
  static const String visitanteEnCamino =
      'Visitante en camino — en espera de ingreso al campus.';
  static const String esperandoRegistroLlegada =
      'El visitante está en institución. Confirma cuando llegue contigo al encuentro.';
  static const String botonLlegoConSolicitante = 'Llegó con el solicitante';
  static const String botonSeDirigeSalida = 'Se dirige a la salida';
  static const String enviosQrContador = 'Envíos de QR';
  static const String labelFecha = 'Fecha';
  static const String labelHora = 'Hora';
  static const String labelMotivo = 'Motivo de visita';
  static const String labelToleranciaAntes = 'Antes (min)';
  static const String labelToleranciaDespues = 'Después (min)';
  static const String labelToleranciaLlegada = 'Tolerancia de llegada';
  static const String botonEnviarSolicitud = 'Enviar solicitud';
  static const String botonAgregarVisitante = 'Agregar visitante';

  // ── Visit request errors ─────────────────────────────────────────────────
  static const String errorCamposIncompletos =
      'Complete todos los datos requeridos';
  static const String errorNombreMinimo =
      'Ingrese un nombre válido (mínimo 5 caracteres)';
  static const String errorCorreoInvalido = 'Ingrese un correo válido';
  static const String errorCorreoDuplicado =
      'No se permiten correos duplicados en el grupo';
  static const String errorTipoVisita = 'Seleccione el tipo de visitante';
  static const String errorDepartamento =
      'Seleccione el departamento destino';
  static const String errorSolicitudFallida =
      'No fue posible crear la solicitud. Intente nuevamente';
  static const String errorCatalogoNoDisponible =
      'No fue posible cargar los datos. Intente nuevamente';

  // ── Visit request states ─────────────────────────────────────────────────
  static const String estadoPendiente = 'Pendiente';
  static const String estadoAutorizada = 'Autorizada';
  static const String estadoRechazada = 'Rechazada';
  static const String estadoCancelada = 'Cancelada';

  // ── Visit request success ────────────────────────────────────────────────
  static const String solicitudEnviada = 'Solicitud enviada';
  static const String solicitudRegistrada =
      'Visita registrada correctamente.\nFolio: ';

  // ── Authorization ─────────────────────────────────────────────────────────
  static const String tituloAutorizaciones = 'Autorizar visitas';
  static const String botonAutorizar = 'Autorizar';
  static const String noAutorizarSolicitudPropia =
      'No puede autorizar ni rechazar sus propias solicitudes.';
  static const String solicitudYaProcesadaAutorizador =
      'Esta solicitud ya fue procesada o no está en su ámbito.';
  static const String botonRechazar = 'Rechazar';
  static const String solicitudYaAutorizada = 'La solicitud ya fue autorizada';
  static const String exitoAutorizacion =
      'Su solicitud ha sido autorizada. Ya puedes enviar el código QR a tu visitante';
  static const String exitoRechazo = 'Su solicitud fue rechazada';

  // ── QR ────────────────────────────────────────────────────────────────────
  static const String preguntaEnviarQr =
      '¿Desea enviar el pase QR al visitante?';
  static const String botonMandar = 'Mandar';
  static const String exitoEnvioQr =
      'Se envió el pase QR con instrucciones de acceso.';
  static const String errorEnvioQr =
      'No fue posible enviar el pase. Intente más tarde.';
  static const String exitoExtensionQr =
      'La vigencia del pase QR ha sido extendida.';
  static const String errorExtensionQr =
      'No fue posible extender la vigencia del QR.';
  static const String botonNotificarExtensionAnfitrion =
      'Notificar al anfitrión para extender tiempo';
  static const String exitoNotificacionExtension =
      'Notificación enviada al anfitrión. Tiene 2 minutos para responder. '
      'El visitante será avisado por correo.';
  static const String errorNotificacionExtension =
      'No se pudo enviar la notificación. Intenta de nuevo.';
  static const String labelMinutosExtraExtension = 'Minutos extra de acceso';
  static const String exitoExtensionAnfitrion =
      'Tiempo extendido. El vigilante ya puede registrar el ingreso.';
  static const String errorExtensionAnfitrion =
      'No fue posible extender el tiempo. Intenta nuevamente.';
  static const String exitoRechazoExtension =
      'Extensión denegada. Se notificó al visitante por correo.';
  static const String errorRechazoExtension =
      'No fue posible registrar el rechazo. Intenta nuevamente.';
  static const String limiteReenvios =
      'Ha alcanzado el límite de 3 reenvíos para esta solicitud. Contacte al administrador si necesita asistencia';

  // ── Access control ───────────────────────────────────────────────────────
  static const String tituloEscanerQr = 'Escanear QR';
  static const String tituloVisitasHoy = 'Visitas de hoy';
  static const String accesoPermitido = 'Acceso permitido';
  static const String accesoDenegado = 'Acceso denegado';
  static const String errorRegistroAccesoRecuperacion =
      'No se pudo registrar el acceso. Intente nuevamente o contacte soporte.';
  static const String accesoFueraHorario = 'Acceso fuera del horario permitido.';
  static const String qrVencidoHora = 'Código vencido por hora';
  static const String qrVencidoFecha = 'Código vencido por fecha';
  static const String qrVencidoTolerancia = 'Código vencido por tolerancia';
  static const String errorListaExclusion =
      'Acceso denegado: visitante en lista de exclusión. No permitir ingreso';
  static const String errorValidacionExclusion =
      'No fue posible validar exclusión. Acceso denegado por precaución';
  static const String avisoVisitanteEnExclusion =
      'Este visitante está en la lista de exclusión. No puede registrarse ni crear solicitudes de visita.';
  static const String tituloAvisoExclusion = 'Visitante no permitido';
  static String mensajeSolicitudExclusion(List<String> nombres) =>
      'No se puede crear la solicitud. Los siguientes visitantes están en lista de exclusión: ${nombres.join(', ')}.';
  static String mensajeNoPermitidoExclusion(List<String> nombres) {
    if (nombres.isEmpty) {
      return avisoVisitanteEnExclusion;
    }
    if (nombres.length == 1) {
      return 'No se puede realizar la solicitud. A ${nombres.first} no se le '
          'permite el acceso por estar en la lista de exclusión.';
    }
    return 'No se puede realizar la solicitud. Los siguientes visitantes no '
        'tienen permitido el acceso: ${nombres.join(', ')}.';
  }
  static const String exitoEntrada = 'Entrada registrada correctamente';
  static const String exitoSalida = 'Salida registrada correctamente';
  static const String flujoEstadosAutocompletados =
      'Se completaron pasos pendientes del recorrido antes de registrar la salida.';
  static const String errorRegistroSalida =
      'No fue posible registrar salida';

  // ── Notifications ────────────────────────────────────────────────────────
  static const String notifSolicitudAutorizada =
      'Su solicitud ha sido autorizada.';
  static const String notifSolicitudRechazada =
      'Su solicitud fue rechazada.';
  static const String notifVisitanteIngreso =
      'El visitante ha ingresado al campus';
  static const String notifPermanenciaExcedida =
      'El visitante excede tiempo permitido en campus';
  static const String notifSolicitudCancelada =
      'Tu solicitud fue cancelada automáticamente por no recibir autorización';

  // ── Visit confirmation ───────────────────────────────────────────────────
  static const String exitoConfirmacionLlegada = 'Visita confirmada en oficina';
  static const String errorConfirmacionLlegada =
      'No fue posible registrar llegada';
  static const String errorConfirmacionSalida =
      'No fue posible registrar salida';

  // ── General ──────────────────────────────────────────────────────────────
  static const String botonAceptar = 'Aceptar';
  static const String botonVolver = 'Volver';
  static const String botonGuardar = 'Guardar';
  static const String botonEnviar = 'Enviar';
  static const String labelEnConstruccion = 'En construcción';
  static const String errorGeneral =
      'Ocurrió un error inesperado. Intente nuevamente';
  static const String errorSinConexion =
      'Sin conexión. Verifique su red e intente nuevamente';
}