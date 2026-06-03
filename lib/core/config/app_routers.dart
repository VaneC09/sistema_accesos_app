// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_routers.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Centralized app routes (MPF §6.5).
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class AppRoutes {
  AppRoutes._();

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String loginVigilante = '/login-vigilante';
  static const String home = '/home';

  // ── Visit requests ────────────────────────────────────────────────────────
  static const String nuevaSolicitud = '/solicitudes/nueva';
  static const String misSolicitudes = '/solicitudes';
  static const String detalleSolicitud = '/solicitudes/detalle';

  // ── Authorization ─────────────────────────────────────────────────────────
  static const String autorizaciones = '/autorizaciones';
  static const String detalleAutorizacion = '/autorizaciones/detalle';

  // ── QR ────────────────────────────────────────────────────────────────────
  static const String detalleQr = '/qr/detalle';

  // ── Access control (security guard) ───────────────────────────────────────
  static const String escaner = '/acceso/escaner';
  static const String visitasHoy = '/acceso/visitas-hoy';

  // ── Visit confirmation ───────────────────────────────────────────────────
  static const String confirmacionVisita = '/visita/confirmacion';
}