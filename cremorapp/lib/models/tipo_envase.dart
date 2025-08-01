// En lib/models/tipo_envase.dart

class TipoEnvase {
  final int idTipoEnvase;
  // CAMBIO 1: El campo ahora se llama 'nombre', igual que en la API.
  final String nombre; 
  // CAMBIO 2: Añadimos los otros campos que envía la API, y los hacemos nulables.
  final String? descripcionDetallada; 
  final double? pesoGramos;

  TipoEnvase({
    required this.idTipoEnvase,
    required this.nombre,
    this.descripcionDetallada, // Ya no es 'required'
    this.pesoGramos,          // Ya no es 'required'
  });

  // CAMBIO 3: El constructor de fábrica ahora usa los nombres y tipos correctos.
  factory TipoEnvase.fromJson(Map<String, dynamic> json) {
    return TipoEnvase(
      idTipoEnvase: json['id_tipo_envase'],
      // Usamos el campo 'nombre' que sí viene de la API.
      nombre: json['nombre'] ?? 'Sin nombre', // '??' para dar un valor por defecto si viniera nulo.

      // Usamos 'descripcion_detallada' y lo aceptamos como nulable.
      descripcionDetallada: json['descripcion_detallada'], 
      
      // Usamos 'peso_gramos' y lo aceptamos como nulable.
      // Hacemos una comprobación segura para evitar errores.
      pesoGramos: (json['peso_gramos'] as num?)?.toDouble(),
    );
  }
}