import 'dart:convert';
import 'dart:async'; // Importado para manejo de timeouts
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN CENTRALIZADA
import '../config/api_config.dart';

// Este servicio también usa PersonaService, que ya está refactorizado.
import 'persona_service.dart';

class ReemplazoService {
  // 2. ELIMINA LA IP LOCAL. Ya no es necesaria.
  // static const _baseUrl = 'http://192.168.18.8:8001/reemplazos/'; // <- Esta línea se va

  /// Obtiene los reemplazos asociados a una persona que ha sido reemplazada.
  ///
  /// MEJORA: Filtra en el servidor para mayor eficiencia.
  /// El endpoint en el servidor debe soportar algo como: /reemplazos/?persona_reemplazada_id=123
  static Future<List<Map<String, dynamic>>> obtenerReemplazos(int idPersonaReemplazada) async {
    try {
      // 3. USA ApiConfig.baseUrl y un query parameter para eficiencia
      final url = Uri.parse('${ApiConfig.baseUrl}/reemplazos/?persona_reemplazada_id=$idPersonaReemplazada');
      print('🔄 Obteniendo reemplazos para persona $idPersonaReemplazada desde: $url');

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final resultado = List<Map<String, dynamic>>.from(data);
        print('✅ Reemplazos obtenidos: ${resultado.length}');
        return resultado;
      } else {
        print('❌ Error del servidor al obtener reemplazos: ${response.statusCode} - ${response.body}');
        throw Exception('Error al obtener reemplazos: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en la llamada a obtenerReemplazos: $e');
      rethrow;
    }
  }

  /// Registra un nuevo reemplazo.
  ///
  /// Devuelve el reemplazo creado como un Map.
  static Future<Map<String, dynamic>> registrarReemplazo({
    required int idPersonaReemplazada,
    required String tipoPersona, // "Interna" o "Externa"
    required String cedulaReemplazo,
    required String nombreReemplazo,
    required String motivo,
    required DateTime inicio,
    required DateTime fin,
  }) async {
    try {
      // 3. USA ApiConfig.baseUrl
      final url = Uri.parse('${ApiConfig.baseUrl}/reemplazos/');
      print('📡 Registrando reemplazo en: $url');

      final tipoReemplazo = tipoPersona == 'Interna' ? 'INTERNO' : 'EXTERNO';
      
      final Map<String, dynamic> body = {
        'id_persona_reemplazada': idPersonaReemplazada,
        'tipo_reemplazo': tipoReemplazo,
        'fecha_inicio': inicio.toIso8601String(),
        'fecha_fin': fin.toIso8601String(),
        'motivo': motivo,
        'estado': 'ACTIVO',
      };

      if (tipoPersona == 'Interna') {
        // La llamada a PersonaService ahora es más robusta gracias a su propia refactorización.
        final persona = await PersonaService.getPersonaByNumero(cedulaReemplazo);
        body['id_persona_reemplazo'] = persona['id_persona'];
      } else {
        body['nombre_externo'] = nombreReemplazo;
        body['contacto_externo'] = cedulaReemplazo;
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      // Éxito si se crea (201) o si el backend devuelve OK (200).
      if (response.statusCode == 201 || response.statusCode == 200) {
        print('✅ Reemplazo registrado exitosamente.');
        return json.decode(response.body);
      } else {
        print('❌ Error al registrar reemplazo: ${response.statusCode} - ${response.body}');
        throw Exception('Error al registrar reemplazo: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en la llamada a registrarReemplazo: $e');
      rethrow;
    }
  }

  /// Marca un reemplazo como CANCELADO usando una petición DELETE.
  static Future<void> cancelarReemplazo(int idReemplazo) async {
    try {
      // 3. USA ApiConfig.baseUrl
      final url = Uri.parse('${ApiConfig.baseUrl}/reemplazos/$idReemplazo/');
      print('🗑️ Cancelando reemplazo $idReemplazo en: $url');

      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      // Éxito si devuelve 204 (No Content) o 200 (OK).
      if (response.statusCode == 204 || response.statusCode == 200) {
        print('✅ Reemplazo $idReemplazo cancelado exitosamente.');
      } else {
        print('❌ Error al cancelar reemplazo: ${response.statusCode} - ${response.body}');
        throw Exception('Error al cancelar reemplazo: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en la llamada a cancelarReemplazo: $e');
      rethrow;
    }
  }
}