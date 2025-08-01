 // lib/models/movimiento_bodega_model.dart

class MovimientoBodega {
  final int idMovimiento;
  final int idArticulo;
  final double cantidad;
  final String? descripcion;
  final DateTime fecha;
  final int idPersonaResponsable;
  // Opcional: podrías añadir más datos del artículo si tu API los devuelve
  // final String? nombreArticulo;

  MovimientoBodega({
    required this.idMovimiento,
    required this.idArticulo,
    required this.cantidad,
    this.descripcion,
    required this.fecha,
    required this.idPersonaResponsable,
    // this.nombreArticulo,
  });

  factory MovimientoBodega.fromJson(Map<String, dynamic> json) {
    return MovimientoBodega(
      idMovimiento: json['id_movimiento'] ?? 0,
      idArticulo: json['id_articulo'] ?? 0,
      // La solución al error de la pantalla roja
      cantidad: (json['cantidad'] as num?)?.toDouble() ?? 0.0,
      descripcion: json['descripcion'],
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : DateTime.now(),
      idPersonaResponsable: json['id_persona_responsable'] ?? 0,
      // nombreArticulo: json['articulo']?['nombre'], // Ejemplo si anidas datos
    );
  }
}

// También, crea un modelo para ENVIAR los datos del movimiento,
// ya que no necesitas enviar todos los campos.
class NuevoMovimiento {
  final int idArticulo;
  final double cantidad; // Positiva para entrada, negativa para salida
  final String? descripcion;
  final int idPersonaResponsable;

  NuevoMovimiento({
    required this.idArticulo,
    required this.cantidad,
    this.descripcion,
    required this.idPersonaResponsable,
  });

  Map<String, dynamic> toJson() => {
    'id_articulo': idArticulo,
    'cantidad': cantidad,
    'descripcion': descripcion,
    'id_persona_responsable': idPersonaResponsable,
  };
}