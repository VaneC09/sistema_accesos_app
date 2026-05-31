// =============================================================================
// Contador local de envíos QR (respaldo si el API no devuelve reenvios)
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

  /// Primer envío + hasta [AppConfig.maxReenviosQr] reenvíos (alineado con backend).
  static bool puedeEnviar(int contador) =>
      contador < AppConfig.maxReenviosQr + 1;
}
