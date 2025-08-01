// lib/models/produccion_helados_models.dart

// Modelo para los datos que se envían al backend
class InsumoConsumido {
  final int idArticulo;
  final double cantidadConsumida;
  InsumoConsumido({required this.idArticulo, required this.cantidadConsumida});
  Map<String, dynamic> toJson() => {'id_articulo': idArticulo, 'cantidad_consumida': cantidadConsumida};
}

class DetalleProduccionHelado {
  final int idProductoHelado;
  final int cantidad;
  final String destinatario;
  DetalleProduccionHelado({required this.idProductoHelado, required this.cantidad, required this.destinatario});
  Map<String, dynamic> toJson() => {'id_producto_helado': idProductoHelado, 'cantidad': cantidad, 'destinatario': destinatario};
}

class FinalizarProcesoPayload {
  final String numeroLote;
  final List<DetalleProduccionHelado> detallesProduccion;
  FinalizarProcesoPayload({required this.numeroLote, required this.detallesProduccion});
  Map<String, dynamic> toJson() => {'numero_lote': numeroLote, 'detalles_produccion': detallesProduccion.map((d) => d.toJson()).toList()};
}

// Modelo para los datos que se reciben del backend
class ProcesoHelados {
  final int idProduccion;
  final String estado;
  final double? lecheIngresadaLitros;

  ProcesoHelados({
    required this.idProduccion,
    required this.estado,
    this.lecheIngresadaLitros,
  });

  factory ProcesoHelados.fromJson(Map<String, dynamic> json) {
    return ProcesoHelados(
      idProduccion: json['id_produccion'],
      estado: json['estado'],
      lecheIngresadaLitros: (json['leche_ingresada_litros'] as num?)?.toDouble(),
    );
  }
}