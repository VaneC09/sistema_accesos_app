// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ITT Access System';

  @override
  String get action_accept => 'OK';

  @override
  String get action_cancel => 'Cancel';

  @override
  String get action_retry => 'Retry';

  @override
  String get action_login => 'Sign in';

  @override
  String get error_network_title => 'No Internet connection';

  @override
  String get error_network_detail => 'Check your network and try again';

  @override
  String get error_timeout_title => 'Request took too long';

  @override
  String get error_timeout_detail => 'Check your connection and try again';

  @override
  String get error_session_title => 'Your session has expired';

  @override
  String get error_session_detail => 'Sign in again to continue';

  @override
  String get error_forbidden_title => 'You do not have access to this section';

  @override
  String get error_forbidden_detail =>
      'Contact the administrator if you believe this is an error';

  @override
  String get error_validation_title => 'Check the information entered';

  @override
  String get error_validation_detail => 'Some fields are not valid';

  @override
  String get error_server_title => 'Something went wrong';

  @override
  String get error_server_detail => 'Try again later or contact support';

  @override
  String get error_generic_title => 'Could not complete the action';

  @override
  String get error_generic_detail => 'Try again';

  @override
  String get error_exclusion_title => 'Visitor not allowed';

  @override
  String get error_exclusion_detail =>
      'This visitor is on the exclusion list and cannot register or request visits';

  @override
  String get msg_solicitud_enviada => 'Request submitted';

  @override
  String get msg_visita_registrada => 'Visit registered successfully';

  @override
  String get form_email_label => 'Email address';

  @override
  String get form_required_fields => 'Complete all required fields';

  @override
  String exclusion_blocked_single(String visitorName) {
    return 'Cannot submit the request. $visitorName is not allowed access because they are on the exclusion list.';
  }

  @override
  String exclusion_blocked_many(String visitorNames) {
    return 'Cannot submit the request. The following visitors are not allowed access: $visitorNames';
  }
}
