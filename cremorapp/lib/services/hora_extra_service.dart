import 'dart:convert';
import 'dart:async'; // Importado para manejo de timeouts si se necesita
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN CENTRALIZADA
// Asegúrate de que la ruta sea correcta desde este archivo.
import '../config/api_config.dart';

class HoraExtraService {
  // 2. ELIMINA LA IP LOCAL. Ya no es necesaria aquí.
  // static const _baseUrl = 'http://192.168.18.8:8001/horas-extras/'; // <- Esta línea se va

  /// Obtiene el historial de horas extras para una persona específica.
  ///
  /// MEJORA: Ahora filtra directamente en el servidor usando un query parameter,
  /// lo cual es mucho más eficiente que traer todos los registros y filtrar en el cliente.
  /// El endpoint en el servidor debe soportar algo como: /horas-extras/?persona_id=123
  static Future<List<Map<String, dynamic>>> obtenerHorasExtras(int idPersona) async {
    try {
      // 3. USA ApiConfig.baseUrl y un query parameter para eficiencia
      final url = Uri.parse('${ApiConfig.baseUrl}/horas-extras/?persona_id=$idPersona');
      print('🔄 Obteniendo horas extras desde: $url');

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        // El servidor ya filtró los datos, no es necesario hacerlo en el cliente.
        final resultado = List<Map<String, dynamic>>.from(data);
        print('✅ Horas extras obtenidas: ${resultado.length} registros.');
        return resultado;
      } else {
        print('❌ Error del servidor al obtener horas extra: ${response.statusCode} - ${response.body}');
        throw Exception('Error al obtener horas extra: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en la llamada a obtenerHorasExtras: $e');
      rethrow; // Propaga el error para que la UI pueda manejarlo (e.g., mostrar un mensaje)
    }
  }

  /// Registra una nueva solicitud de hora extra.
  static Future<Map<String, dynamic>> registrarHoraExtra({
    required int idPersona,
    required int idPuesto,
    required String motivo,
    required DateTime inicio,
    required DateTime fin,
  }) async {
    try {
      // 3. USA ApiConfig.baseUrl
      final url = Uri.parse('${ApiConfig.baseUrl}/horas-extras/');
      print('📡 Registrando hora extra en: $url');

      final body = {
        'id_persona': idPersona,
        'id_puesto': idPuesto,
        'tipo_registro': 'HORA', // Este campo parece específico de tu API
        'motivo': motivo,
        'fecha_hora_inicio': inicio.toIso8601String(),
        'fecha_hora_fin': fin.toIso8601String(),
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      // 201 Created es el código estándar para un POST que crea un recurso.
      if (response.statusCode == 201) {
        print('✅ Hora extra registrada exitosamente.');
        return json.decode(response.body); // Devuelve el objeto creado
      } else {
        print('❌ Error al registrar hora extra: ${response.statusCode} - ${response.body}');
        throw Exception('Error al registrar hora extra: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en la llamada a registrarHoraExtra: $e');
      rethrow;
    }
  }
}