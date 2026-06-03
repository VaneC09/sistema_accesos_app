// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : authorization_rules.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Visit authorization business rules.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

class AuthorizationRules {
  AuthorizationRules._();

  static const Map<String, List<String>> _matrizAutorizadores = {
    'mauro': ['hugo.rm', 'imillanf'],
    'hugo.rm': ['rcanor', 'mauro', 'v'],
    'jmillanf': ['accesosittol', 'mauro'],
  };

  static String normalizarUsuario(String raw) {
    var u = raw.trim().toLowerCase();
    if (u.contains('@')) {
      u = u.split('@').first;
    }
    return u;
  }

  static bool esAutorizadorEnMatriz(String usuarioSam) {
    return _matrizAutorizadores.containsKey(normalizarUsuario(usuarioSam));
  }

  static bool solicitanteEstaEnListaDelAutorizador({
    required String usuarioAutorizadorSam,
    required String? usuarioSolicitanteSam,
  }) {
    final autorizador = normalizarUsuario(usuarioAutorizadorSam);
    final solicitante = usuarioSolicitanteSam == null
        ? ''
        : normalizarUsuario(usuarioSolicitanteSam);
    if (solicitante.isEmpty) return true;
    final lista = _matrizAutorizadores[autorizador];
    if (lista == null) return true;
    return lista.contains(solicitante);
  }

  static bool esSolicitudPropia({
    required int idEmpleadoAutorizador,
    required int? idSolicitante,
  }) {
    if (idSolicitante == null || idSolicitante <= 0) return false;
    return idEmpleadoAutorizador == idSolicitante;
  }

  static bool puedeAutorizar({
    required int idEmpleadoAutorizador,
    required int? idSolicitante,
    required String estado,
    required String usuarioAutorizadorSam,
    String? usuarioSolicitanteSam,
  }) {
    if (estado != 'Pendiente') return false;
    if (esSolicitudPropia(
      idEmpleadoAutorizador: idEmpleadoAutorizador,
      idSolicitante: idSolicitante,
    )) {
      return false;
    }
    if (esAutorizadorEnMatriz(usuarioAutorizadorSam)) {
      return solicitanteEstaEnListaDelAutorizador(
        usuarioAutorizadorSam: usuarioAutorizadorSam,
        usuarioSolicitanteSam: usuarioSolicitanteSam,
      );
    }
    return true;
  }
}
