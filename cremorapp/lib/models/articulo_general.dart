// lib/models/articulo_general.dart

class ArticuloGeneral {
  final int? idArticulo; // Es opcional porque no se envía al crear un artículo nuevo
  final String nombre;
  final String? descripcion;
  final String categoria;
  final String unidadAlmacen;
  final String unidadConsumo;

  ArticuloGeneral({
    this.idArticulo,
    required this.nombre,
    this.descripcion,
    required this.categoria,
    required this.unidadAlmacen,
    required this.unidadConsumo,
  });

  /// Convierte un objeto ArticuloGeneral a un mapa JSON para ser enviado al backend.
  /// Esto es usado por los métodos 'crearArticulo' y 'actualizarArticulo'.
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'unidad_almacen': unidadAlmacen,
      'unidad_consumo': unidadConsumo,
    };
  }
}