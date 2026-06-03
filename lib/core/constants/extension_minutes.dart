// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : extension_minutes.dart
// Description : Allowed QR extension minute options (app + API).
// =============================================================================

/// Options aligned with Laravel [SolicitudExtensionTiempoService::MINUTOS_OPCIONES].
const List<int> kMinutosExtensionOpciones = [15, 30, 45, 60];

const int kMinutosExtensionDefecto = 30;

int normalizarMinutosExtension(int minutos) {
  if (kMinutosExtensionOpciones.contains(minutos)) return minutos;
  return kMinutosExtensionDefecto;
}
