class VisitanteLookupModel {
  final bool existe;
  final String nombre;
  final String apellidos;
  final String correo;
  final bool enListaExclusion;

  const VisitanteLookupModel({
    required this.existe,
    this.nombre = '',
    this.apellidos = '',
    this.correo = '',
    this.enListaExclusion = false,
  });

  factory VisitanteLookupModel.fromJson(Map<String, dynamic> json) {
    return VisitanteLookupModel(
      existe: _leerBool(json['existe']),
      nombre: json['nombre']?.toString() ?? '',
      apellidos: json['apellidos']?.toString() ?? '',
      correo: json['correo']?.toString() ?? '',
      enListaExclusion: _leerBool(json['en_lista_exclusion']),
    );
  }

  static bool _leerBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      final v = value.toLowerCase().trim();
      return v == '1' || v == 'true' || v == 'si' || v == 'sí';
    }
    return false;
  }
}
