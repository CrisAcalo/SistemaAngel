import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

// --- NUEVAS IMPORTACIONES ---
// Importamos los modelos de Dart que creamos para manejar los datos
import '../models/tipo_envase.dart';
import '../models/finalizacion_payload.dart';

class ProcesoService {
  
  // --- MÉTODO NUEVO: Obtener el catálogo de envases ---
  // Este método es crucial para que el diálogo de finalización sepa qué opciones mostrar.
  static Future<List<TipoEnvase>> getTiposEnvase() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/tipos-envase/'));

    if (response.statusCode == 200) {
      // Usamos utf8.decode para manejar correctamente caracteres especiales como 'ñ' o tildes.
      List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
      return body.map((dynamic item) => TipoEnvase.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar los tipos de envase: ${response.body}');
    }
  }

  // --- MÉTODO ACTUALIZADO: Iniciar un proceso de nata ---
  static Future<Map<String, dynamic>> iniciarProceso({
    required int idPersona,
    required int procesoX,
    required int? procesoY,
    required double lecheIngresada,
  }) async {
    try {
      // La ruta del endpoint ahora es '/procesos-nata/'
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/procesos-nata/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_persona': idPersona,
          'proceso_x': procesoX,
          'proceso_y': procesoY,
          'leche_ingresada': lecheIngresada,
        }),
      );

      // El código de éxito para creación es 201 (Created)
      if (response.statusCode == 201) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Error al iniciar proceso: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión al iniciar proceso: $e');
    }
  }

  // --- MÉTODO ACTUALIZADO: Finalizar proceso con el nuevo payload ---
  // Este es el cambio más significativo. Ahora se llama 'finalizarProcesoConLote'.
  static Future<Map<String, dynamic>> finalizarProcesoConLote({
    required int idProcesoNata,
    required int idPersona,
    required FinalizacionPayload payload, // Recibe el objeto complejo
  }) async {
    try {
      // La URL ahora es más explícita y pasa id_persona como query parameter
      final url = Uri.parse(
        '${ApiConfig.baseUrl}/procesos-nata/$idProcesoNata/finalizar?id_persona=$idPersona',
      );

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        // El cuerpo ahora es el JSON del payload completo
        body: jsonEncode(payload.toJson()),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Error al finalizar proceso: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión al finalizar proceso: $e');
    }
  }

  // --- MÉTODO ACTUALIZADO: Obtener el último proceso de nata ---
  static Future<Map<String, dynamic>> obtenerUltimoProceso() async {
    try {
      // La ruta del endpoint ahora es '/procesos-nata/ultimo'
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/procesos-nata/ultimo'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else if (response.statusCode == 404) {
        // Manejar el caso de que no haya procesos, devolviendo un mapa vacío o null
        return {}; 
      }
      else {
        throw Exception('Error al obtener último proceso: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión al obtener último proceso: $e');
    }
  }

  // --- MÉTODO ACTUALIZADO: Listar el historial de procesos de nata ---
  static Future<List<Map<String, dynamic>>> listarProcesos({
    required int pagina,
    int limite = 6,
  }) async {
    try {
      final skip = (pagina - 1) * limite;
      // La ruta del endpoint ahora es '/procesos-nata/'
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/procesos-nata/?skip=$skip&limit=$limite'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((item) => item as Map<String, dynamic>).toList();
      } else {
        throw Exception('Error al listar procesos: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión al listar procesos: $e');
    }
  }
  
  // NOTA: Los métodos 'obtenerProcesos' y 'validarOrdenProcesos' han sido eliminados
  // porque su funcionalidad está ahora integrada o no se corresponde con la nueva API.
  // La validación del orden ahora se maneja en el frontend directamente (como en el
  // ejemplo anterior) y la paginación ya está cubierta por 'listarProcesos'.
}