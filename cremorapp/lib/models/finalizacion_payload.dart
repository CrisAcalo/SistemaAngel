// --- CAMBIO 1: La clase 'DetalleProduccion' ahora representa una entrega individual ---
// y por lo tanto, debe incluir la información del destinatario.

class DetalleProduccion {
  final int idTipoEnvase;
  final int cantidad;
  final String destinatario; // <-- AÑADIDO: El destinatario ahora pertenece a cada detalle.

  DetalleProduccion({
    required this.idTipoEnvase,
    required this.cantidad,
    required this.destinatario, // <-- AÑADIDO al constructor.
  });

  // El método toJson ahora incluye el destinatario para enviarlo a la API.
  Map<String, dynamic> toJson() {
    return {
      'id_tipo_envase': idTipoEnvase,
      'cantidad': cantidad,
      'destinatario': destinatario,
    };
  }
}


// --- CAMBIO 2: La clase 'FinalizacionPayload' ya no necesita un destinatario principal ---
// Su única responsabilidad es agrupar la información del lote y la lista de entregas.

class FinalizacionPayload {
  final String numeroLote;
  final double? lecheSobrante;
  final List<DetalleProduccion> detallesProduccion;

  FinalizacionPayload({
    required this.numeroLote,
    this.lecheSobrante,
    required this.detallesProduccion,
  });

  // El método toJson se actualiza para no incluir el campo 'destinatario'.
  Map<String, dynamic> toJson() {
    return {
      'numero_lote': numeroLote,
      'leche_sobrante': lecheSobrante,
      // La lista de detalles ahora enviará la información completa de cada entrega.
      'detalles_produccion': detallesProduccion.map((d) => d.toJson()).toList(),
    };
  }
}