// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_routers.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Centralized app routes (MPF §6.5).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

class AppRoutes {
  AppRoutes._();

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String loginVigilante = '/login-vigilante';
  static const String home = '/home';

  // ── Solicitudes ───────────────────────────────────────────────────────────
  static const String nuevaSolicitud = '/solicitudes/nueva';
  static const String misSolicitudes = '/solicitudes';
  static const String detalleSolicitud = '/solicitudes/detalle';

  // ── Autorización ──────────────────────────────────────────────────────────
  static const String autorizaciones = '/autorizaciones';
  static const String detalleAutorizacion = '/autorizaciones/detalle';

  // ── QR ────────────────────────────────────────────────────────────────────
  static const String detalleQr = '/qr/detalle';

  // ── Control Fde acceso (vigilante) ─────────────────────────────────────────
  static const String escaner = '/acceso/escaner';
  static const String visitasHoy = '/acceso/visitas-hoy';

  // ── Confirmación de visita ────────────────────────────────────────────────
  static const String confirmacionVisita = '/visita/confirmacion';
}