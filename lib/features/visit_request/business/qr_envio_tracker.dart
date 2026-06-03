// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : qr_envio_tracker.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Local QR send counter tracking.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/config/app_config.dart';

class QrEnvioTracker {
  static const _storage = FlutterSecureStorage();

  QrEnvioTracker._();

  static String _clave(int idSolicitud) => 'qr_envios_count_$idSolicitud';

  static Future<int> obtenerContador(int idSolicitud) async {
    final raw = await _storage.read(key: _clave(idSolicitud));
    return int.tryParse(raw ?? '') ?? 0;
  }

  static Future<void> registrarEnvio(int idSolicitud) async {
    final actual = await obtenerContador(idSolicitud);
    final nuevo = actual + 1;
    if (nuevo <= AppConfig.maxReenviosQr + 1) {
      await _storage.write(key: _clave(idSolicitud), value: nuevo.toString());
    }
  }

  static Future<void> sincronizarDesdeApi(int idSolicitud, int reenviosApi) async {
    final local = await obtenerContador(idSolicitud);
    final maximo = reenviosApi > local ? reenviosApi : local;
    await _storage.write(key: _clave(idSolicitud), value: maximo.toString());
  }

  static Future<int> contadorEfectivo({
    required int idSolicitud,
    int reenviosApi = 0,
  }) async {
    final local = await obtenerContador(idSolicitud);
    return reenviosApi > local ? reenviosApi : local;
  }

  /// First send plus up to [AppConfig.maxReenviosQr] resends (aligned with backend).
  static bool puedeEnviar(int contador) =>
      contador < AppConfig.maxReenviosQr + 1;
}
