// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_config.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Global application configuration (MPF §6.5).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class AppConfig {
  AppConfig._();

  /// false → `baseUrlDev` (emulator: same Laravel as web on :8000).
  /// true  → `baseUrlProd` (ngrok). Must point to YOUR `php artisan serve`
  ///         in gestion-accesos; if local web works but the app does not, the tunnel targets another server.
  /// true = ngrok. Debe apuntar al mismo `gestion-accesos` que editas en local.
  static const bool esProduccion = false;

  static const String baseUrlDev  = 'http://10.0.2.2:8000/api';
  static const String baseUrlProd = 'https://decade-trapdoor-wafer.ngrok-free.dev/api';
  static String get baseUrl => esProduccion ? baseUrlProd : baseUrlDev;

  static const int timeoutConexionSegundos  = 10;
  static const int timeoutRespuestaSegundos = 15;
  static const int maxReintentos            = 2;

  // General session
  static const int minutosInactividad  = 30;
  static const int maxIntentosFallidos = 5;

  // Security guard session
  static const int horasJornadaLaboral = 7;

  static const int toleranciaDefaultMinutos = 15;
  static const int maxReenviosQr            = 3;

  static const String dominioInstitucional = '@toluca.tecnm.mx';

  static const List<String> areasVigilante = [
    'Entrada vehicular 1',
    'Entrada vehicular 2',
    'Entrada vehicular 3',
    'Entrada vehicular 4',
    'Entrada vehicular 5',
    'Entrada peatonal principal',
  ];

  // Claves de almacenamiento seguro
  static const String claveToken              = 'access_token';
  static const String claveRefreshToken       = 'refresh_token';
  static const String claveUsuario            = 'usuario_data';
  static const String claveRol                = 'usuario_rol';
  static const String claveInicioJornada      = 'vigilante_inicio_jornada';
  static const String claveUltimaActividadVigilante = 'vigilante_ultima_actividad_ts';

  // Security guard-only keys (phone and area for API payloads)
  static const String claveTelefonoVigilante  = 'vigilante_telefono';
  static const String claveAreaVigilante      = 'vigilante_area';
}