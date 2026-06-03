// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : base_usecase.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Reusable base use case (MPF §6.1).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

// Caso de uso con parámetros
abstract class BaseUseCase<Tipo, Parametros> {
  Future<Tipo> ejecutar(Parametros parametros);
}

// Caso de uso sin parámetros
abstract class BaseUseCaseSinParametros<Tipo> {
  Future<Tipo> ejecutar();
}

// Parámetros vacíos para casos de uso sin entrada
class SinParametros {
  const SinParametros();
}