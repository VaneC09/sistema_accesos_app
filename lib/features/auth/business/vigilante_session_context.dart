// =============================================================================
// Sesión del vigilante: teléfono y área obligatorios en todas las peticiones API.
// =============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exceptions.dart';
import '../data/auth_model.dart';

class VigilanteDatosSesion {
  final String telefono;
  final String area;

  const VigilanteDatosSesion({
    required this.telefono,
    required this.area,
  });
}

class VigilanteSessionContext {
  VigilanteSessionContext._();

  static const _storage = FlutterSecureStorage();

  /// Lee teléfono/área de claves dedicadas; si faltan, restaura desde [AuthModel] guardado.
  static Future<VigilanteDatosSesion> requerirDatos() async {
    var telefono =
        (await _storage.read(key: AppConfig.claveTelefonoVigilante) ?? '').trim();
    var area =
        (await _storage.read(key: AppConfig.claveAreaVigilante) ?? '').trim();

    if (telefono.isEmpty || area.isEmpty) {
      final restaurado = await _restaurarDesdeUsuarioGuardado();
      if (restaurado != null) {
        telefono = restaurado.telefono;
        area = restaurado.area;
      }
    }

    if (telefono.length != 10) {
      throw const ValidationException(
        mensaje:
            'Debe identificarse con su número de teléfono (10 dígitos) antes de continuar.',
      );
    }

    if (area.isEmpty) {
      throw const ValidationException(
        mensaje: 'Debe seleccionar el área de vigilancia antes de continuar.',
      );
    }

    await sincronizarAlmacenamiento(telefono: telefono, area: area);

    return VigilanteDatosSesion(telefono: telefono, area: area);
  }

  static Future<VigilanteDatosSesion?> _restaurarDesdeUsuarioGuardado() async {
    final usuarioJson = await _storage.read(key: AppConfig.claveUsuario);
    if (usuarioJson == null) return null;

    final modelo = AuthModel.fromString(usuarioJson);
    if (modelo.rol != 'vigilante') return null;

    final telefono = modelo.telefono.trim();
    final area = modelo.area.trim();
    if (telefono.isEmpty && area.isEmpty) return null;

    return VigilanteDatosSesion(telefono: telefono, area: area);
  }

  static Future<void> sincronizarAlmacenamiento({
    required String telefono,
    required String area,
  }) async {
    await _storage.write(
      key: AppConfig.claveTelefonoVigilante,
      value: telefono,
    );
    await _storage.write(
      key: AppConfig.claveAreaVigilante,
      value: area,
    );
  }
}
