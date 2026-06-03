// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_exceptions.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Core shared module — App Exceptions.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

/// Base system exception with optional module and code.
class AppException implements Exception {
  final String mensaje;
  final String? codigo;
  final String modulo;

  const AppException({
    required this.mensaje,
    required this.modulo,
    this.codigo,
  });

  @override
  String toString() => '[$modulo] ${codigo ?? ''}: $mensaje';
}

/// Network or connectivity failure (timeout, offline, DNS).
class NetworkException extends AppException {
  const NetworkException({required super.mensaje})
      : super(modulo: 'RED', codigo: 'NET_001');
}

/// Invalid credentials or rejected token (HTTP 401).
class UnauthorizedException extends AppException {
  const UnauthorizedException({required super.mensaje})
      : super(modulo: 'AUTH', codigo: 'AUTH_401');
}

/// Forbidden access (HTTP 403).
class ForbiddenException extends AppException {
  const ForbiddenException({required super.mensaje})
      : super(modulo: 'AUTH', codigo: 'AUTH_403');
}

/// Resource not found (HTTP 404).
class NotFoundException extends AppException {
  const NotFoundException({required super.mensaje})
      : super(modulo: 'API', codigo: 'API_404');
}

/// Server error (HTTP 5xx).
class ServerException extends AppException {
  const ServerException({required super.mensaje})
      : super(modulo: 'SERVIDOR', codigo: 'SRV_500');
}

/// Business rule or data validation error (client or 400/422).
class ValidationException extends AppException {
  const ValidationException({required super.mensaje})
      : super(modulo: 'VALIDACION', codigo: 'VAL_001');
}

/// HTTP request timeout.
class TimeoutException extends AppException {
  const TimeoutException({required super.mensaje})
      : super(modulo: 'RED', codigo: 'NET_408');
}

/// Session closed due to inactivity (security guard).
class SessionExpiredException extends AppException {
  const SessionExpiredException()
      : super(
          mensaje: 'Sesión cerrada por inactividad',
          modulo: 'AUTH',
          codigo: 'AUTH_SESSION',
        );
}

/// Account blocked after failed attempts.
class AccountBlockedException extends AppException {
  const AccountBlockedException()
      : super(
          mensaje: 'Acceso bloqueado por múltiples intentos fallidos',
          modulo: 'AUTH',
          codigo: 'AUTH_BLOCKED',
        );
}

/// QR code format invalid for the system.
class QrInvalidException extends AppException {
  const QrInvalidException({required super.mensaje})
      : super(modulo: 'QR', codigo: 'QR_001');
}

/// Visitor on exclusion list (access denied).
class ExclusionListException extends AppException {
  const ExclusionListException({String? mensaje})
      : super(
          mensaje: mensaje ??
              'El visitante está en la lista de exclusión y no puede ingresar',
          modulo: 'ACCESO',
          codigo: 'ACC_001',
        );
}
