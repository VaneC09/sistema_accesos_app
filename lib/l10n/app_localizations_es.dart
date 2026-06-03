// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Sistema de Accesos ITT';

  @override
  String get action_accept => 'Aceptar';

  @override
  String get action_cancel => 'Cancelar';

  @override
  String get action_retry => 'Reintentar';

  @override
  String get action_login => 'Iniciar sesión';

  @override
  String get error_network_title => 'Sin conexión a Internet';

  @override
  String get error_network_detail => 'Revisa tu red y vuelve a intentarlo';

  @override
  String get error_timeout_title => 'La solicitud tardó demasiado';

  @override
  String get error_timeout_detail => 'Verifica tu conexión y reintenta';

  @override
  String get error_session_title => 'Tu sesión ha expirado';

  @override
  String get error_session_detail => 'Inicia sesión de nuevo para continuar';

  @override
  String get error_forbidden_title => 'No tienes acceso a esta sección';

  @override
  String get error_forbidden_detail =>
      'Contacta al administrador si crees que es un error';

  @override
  String get error_validation_title => 'Revisa los datos ingresados';

  @override
  String get error_validation_detail => 'Algunos campos no son válidos';

  @override
  String get error_server_title => 'Algo salió mal';

  @override
  String get error_server_detail => 'Intenta más tarde o contacta soporte';

  @override
  String get error_generic_title => 'No se pudo completar la acción';

  @override
  String get error_generic_detail => 'Intenta nuevamente';

  @override
  String get error_exclusion_title => 'Visitante no permitido';

  @override
  String get error_exclusion_detail =>
      'Este visitante está en la lista de exclusión. No puede registrarse ni crear solicitudes de visita.';

  @override
  String get msg_solicitud_enviada => 'Solicitud enviada';

  @override
  String get msg_visita_registrada => 'Visita registrada correctamente';

  @override
  String get form_email_label => 'Correo electrónico';

  @override
  String get form_required_fields => 'Complete todos los datos requeridos';

  @override
  String exclusion_blocked_single(String visitorName) {
    return 'No se puede realizar la solicitud. A $visitorName no se le permite el acceso por estar en la lista de exclusión.';
  }

  @override
  String exclusion_blocked_many(String visitorNames) {
    return 'No se puede realizar la solicitud. Los siguientes visitantes no tienen permitido el acceso: $visitorNames';
  }
}
