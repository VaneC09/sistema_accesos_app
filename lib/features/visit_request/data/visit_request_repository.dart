// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : visit_request_repository.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit request repository.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import '../../../core/data/base_repository.dart';
import 'cancelacion_solicitud_result.dart';
import 'visit_request_datasource.dart';
import 'visit_request_model.dart';

/// Visit request repository — maps technical errors to domain.
class VisitRequestRepository extends BaseRepository {
  final VisitRequestDatasource _datasource;
  static const String _modulo = 'VISIT_REQUEST_REPOSITORY';

  VisitRequestRepository({VisitRequestDatasource? datasource})
      : _datasource = datasource ?? VisitRequestDatasource();

  Future<VisitRequestModel> crearSolicitud(VisitRequestModel solicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'crearSolicitud',
      mensajeFalloUsuario:
          'No fue posible crear la solicitud. Intente nuevamente',
      operacion: () => _datasource.crearSolicitud(solicitud),
    );
  }

  Future<List<VisitRequestModel>> obtenerMisSolicitudes({
    String? estado,
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'obtenerMisSolicitudes',
      mensajeFalloUsuario:
          'No fue posible obtener las solicitudes. Intente nuevamente',
      operacion: () => _datasource.obtenerMisSolicitudes(
        estado: estado,
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
      ),
    );
  }

  Future<VisitRequestModel> obtenerDetalle(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'obtenerDetalle',
      mensajeFalloUsuario:
          'No fue posible obtener el detalle. Intente nuevamente',
      operacion: () => _datasource.obtenerDetalle(idSolicitud),
    );
  }

  Future<CancelacionSolicitudResult> cancelarSolicitud(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'cancelarSolicitud',
      mensajeFalloUsuario:
          'No fue posible cancelar la solicitud. Intente nuevamente',
      operacion: () => _datasource.cancelarSolicitud(idSolicitud),
    );
  }

  Future<String> eliminarSolicitud(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'eliminarSolicitud',
      mensajeFalloUsuario:
          'No fue posible eliminar la solicitud. Intente nuevamente',
      operacion: () => _datasource.eliminarSolicitud(idSolicitud),
    );
  }

  Future<String> enviarQr(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'enviarQr',
      mensajeFalloUsuario: 'No fue posible enviar el pase. Intente más tarde.',
      operacion: () => _datasource.enviarQr(idSolicitud),
    );
  }

  Future<String> reenviarQr(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'reenviarQr',
      mensajeFalloUsuario:
          'No fue posible reenviar el pase. Intente más tarde.',
      operacion: () => _datasource.reenviarQr(idSolicitud),
    );
  }

  Future<void> extenderQr(int idSolicitud) {
    return ejecutar(
      modulo: _modulo,
      nombreOperacion: 'extenderQr',
      mensajeFalloUsuario: 'No fue posible extender la vigencia del QR.',
      operacion: () => _datasource.extenderQr(idSolicitud),
    );
  }
}
