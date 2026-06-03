import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'ITT Access System'**
  String get appTitle;

  /// No description provided for @action_accept.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get action_accept;

  /// No description provided for @action_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get action_cancel;

  /// No description provided for @action_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get action_retry;

  /// No description provided for @action_login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get action_login;

  /// No description provided for @error_network_title.
  ///
  /// In en, this message translates to:
  /// **'No Internet connection'**
  String get error_network_title;

  /// No description provided for @error_network_detail.
  ///
  /// In en, this message translates to:
  /// **'Check your network and try again'**
  String get error_network_detail;

  /// No description provided for @error_timeout_title.
  ///
  /// In en, this message translates to:
  /// **'Request took too long'**
  String get error_timeout_title;

  /// No description provided for @error_timeout_detail.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get error_timeout_detail;

  /// No description provided for @error_session_title.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get error_session_title;

  /// No description provided for @error_session_detail.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue'**
  String get error_session_detail;

  /// No description provided for @error_forbidden_title.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this section'**
  String get error_forbidden_title;

  /// No description provided for @error_forbidden_detail.
  ///
  /// In en, this message translates to:
  /// **'Contact the administrator if you believe this is an error'**
  String get error_forbidden_detail;

  /// No description provided for @error_validation_title.
  ///
  /// In en, this message translates to:
  /// **'Check the information entered'**
  String get error_validation_title;

  /// No description provided for @error_validation_detail.
  ///
  /// In en, this message translates to:
  /// **'Some fields are not valid'**
  String get error_validation_detail;

  /// No description provided for @error_server_title.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error_server_title;

  /// No description provided for @error_server_detail.
  ///
  /// In en, this message translates to:
  /// **'Try again later or contact support'**
  String get error_server_detail;

  /// No description provided for @error_generic_title.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action'**
  String get error_generic_title;

  /// No description provided for @error_generic_detail.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get error_generic_detail;

  /// No description provided for @error_exclusion_title.
  ///
  /// In en, this message translates to:
  /// **'Visitor not allowed'**
  String get error_exclusion_title;

  /// No description provided for @error_exclusion_detail.
  ///
  /// In en, this message translates to:
  /// **'This visitor is on the exclusion list and cannot register or request visits'**
  String get error_exclusion_detail;

  /// No description provided for @msg_solicitud_enviada.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get msg_solicitud_enviada;

  /// No description provided for @msg_visita_registrada.
  ///
  /// In en, this message translates to:
  /// **'Visit registered successfully'**
  String get msg_visita_registrada;

  /// No description provided for @form_email_label.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get form_email_label;

  /// No description provided for @form_required_fields.
  ///
  /// In en, this message translates to:
  /// **'Complete all required fields'**
  String get form_required_fields;

  /// No description provided for @exclusion_blocked_single.
  ///
  /// In en, this message translates to:
  /// **'Cannot submit the request. {visitorName} is not allowed access because they are on the exclusion list.'**
  String exclusion_blocked_single(String visitorName);

  /// No description provided for @exclusion_blocked_many.
  ///
  /// In en, this message translates to:
  /// **'Cannot submit the request. The following visitors are not allowed access: {visitorNames}'**
  String exclusion_blocked_many(String visitorNames);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
