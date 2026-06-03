// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : error_message_presenter.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Core shared module — Error Message Presenter.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../constants/app_strings.dart';
import '../l10n/l10n_fallback.dart';
import 'app_exceptions.dart';

/// Title/detail pair for dialogs or SnackBars.
class ErrorMessageUi {
  final String titulo;
  final String detalle;

  const ErrorMessageUi({
    required this.titulo,
    required this.detalle,
  });
}

/// Maps technical exceptions to end-user friendly messages.
class ErrorMessagePresenter {
  ErrorMessagePresenter._();

  /// Maximum title length (MPF-OMEGA-05 §4.4).
  static const int maxTitulo = 60;

  /// Maximum detail length (MPF-OMEGA-05 §4.4).
  static const int maxDetalle = 120;

  /// Converts an [AppException] into a normalized UI message.
  static ErrorMessageUi desdeExcepcion(AppException excepcion) {
    return desdeTexto(excepcion.mensaje, tipo: excepcion.runtimeType);
  }

  /// Converts raw or typed text into a non-technical UI message.
  static ErrorMessageUi desdeTexto(
    String mensaje, {
    Type? tipo,
  }) {
    final m = mensaje.trim();
    final lower = m.toLowerCase();

    ErrorMessageUi ui;

    if (tipo == ExclusionListException || _esExclusion(lower)) {
      ui = ErrorMessageUi(
        titulo: AppStrings.tituloAvisoExclusion,
        detalle: m.isNotEmpty ? m : L10nFallback.errorExclusionDetail,
      );
    } else if (tipo == NetworkException ||
        lower.contains('sin conexión') ||
        lower.contains('sin conexion')) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorNetworkTitle,
        detalle: L10nFallback.errorNetworkDetail,
      );
    } else if (tipo == TimeoutException || lower.contains('tiempo de espera')) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorTimeoutTitle,
        detalle: L10nFallback.errorTimeoutDetail,
      );
    } else if (tipo == UnauthorizedException ||
        tipo == SessionExpiredException ||
        tipo == AccountBlockedException ||
        lower.contains('sesión') ||
        lower.contains('sesion') ||
        lower.contains('token')) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorSessionTitle,
        detalle: L10nFallback.errorSessionDetail,
      );
    } else if (tipo == ForbiddenException ||
        lower.contains('permiso') ||
        lower.contains('403')) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorForbiddenTitle,
        detalle: L10nFallback.errorForbiddenDetail,
      );
    } else if (tipo == ValidationException || tipo == QrInvalidException) {
      ui = ErrorMessageUi(
        titulo: L10nFallback.errorValidationTitle,
        detalle: m.isNotEmpty ? m : L10nFallback.errorValidationDetail,
      );
    } else if (tipo == ServerException || lower.contains('servidor')) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorServerTitle,
        detalle: L10nFallback.errorServerDetail,
      );
    } else if (_pareceErrorTecnico(lower)) {
      ui = const ErrorMessageUi(
        titulo: L10nFallback.errorServerTitle,
        detalle: L10nFallback.errorGenericDetail,
      );
    } else {
      ui = ErrorMessageUi(
        titulo: L10nFallback.errorGenericTitle,
        detalle: m.isNotEmpty ? m : L10nFallback.errorGenericDetail,
      );
    }

    return _aplicarLimitesUx(ui);
  }

  static bool _esExclusion(String lower) {
    return lower.contains('exclusión') ||
        lower.contains('exclusion') ||
        lower.contains('no se le permite');
  }

  static bool _pareceErrorTecnico(String lower) {
    return lower.contains('exception') ||
        lower.contains('stack') ||
        lower.contains('dioexception') ||
        lower.contains('http/') ||
        RegExp(r'\b4\d{2}\b').hasMatch(lower) ||
        RegExp(r'\b5\d{2}\b').hasMatch(lower);
  }

  static ErrorMessageUi _aplicarLimitesUx(ErrorMessageUi ui) {
    return ErrorMessageUi(
      titulo: _limitar(ui.titulo, maxTitulo, sinPuntuacionFinal: true),
      detalle: _limitar(ui.detalle, maxDetalle),
    );
  }

  static String _limitar(
    String texto,
    int maximo, {
    bool sinPuntuacionFinal = false,
  }) {
    var t = texto.trim();
    if (t.length <= maximo) {
      if (sinPuntuacionFinal) {
        t = t.replaceAll(RegExp(r'[.!?]+$'), '');
      }
      return t;
    }
    var recortado = t.substring(0, maximo - 1).trimRight();
    if (sinPuntuacionFinal) {
      recortado = recortado.replaceAll(RegExp(r'[.!?]+$'), '');
    }
    return '$recortado…';
  }
}
