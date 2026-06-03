import '../../../core/connection/api_client.dart';
import '../../../core/utils/api_response_helper.dart';
import 'visitante_lookup_model.dart';

class VisitanteLookupDatasource {
  final ApiClient _apiClient;

  VisitanteLookupDatasource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instancia;

  /// Busca visitante por correo (solicitante autenticado).
  Future<VisitanteLookupModel> buscarPorCorreo(String correo) async {
    final respuesta = await _apiClient.get(
      '/visitantes/por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitanteLookupModel.fromJson(data);
  }

  /// Misma consulta para vigilante (ruta pública).
  Future<VisitanteLookupModel> buscarPorCorreoVigilante(String correo) async {
    final respuesta = await _apiClient.get(
      '/vigilante/visitante-por-correo',
      parametros: {'correo': correo.trim()},
    );
    final data = ApiResponseHelper.extraerMapa(respuesta.data);
    return VisitanteLookupModel.fromJson(data);
  }
}
