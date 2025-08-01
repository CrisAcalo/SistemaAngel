import 'dart:convert';
import 'dart:async'; // Importado para manejo de timeouts
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN CENTRALIZADA
// Asegúrate de que la ruta sea correcta desde este archivo.
import '../config/api_config.dart';

class PersonaService {
  // 2. ELIMINA LA IP LOCAL. Ya no la necesitamos aquí.
  // static const String _baseUrl = 'http://192.168.18.8:8001/personas'; // <- Esta línea se va

  /// Obtiene los datos de una persona por su número de identificación.
  static Future<Map<String, dynamic>> getPersonaByNumero(
    String numeroIdentificacion,
  ) async {
    try {
      // 3. USA ApiConfig.baseUrl para construir la URL dinámica.
      final url = Uri.parse('${ApiConfig.baseUrl}/personas/by-id/$numeroIdentificacion');
      print('🔄 Buscando persona con ID: $numeroIdentificacion en: $url');

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          // Lanza un error específico de timeout que se puede capturar.
          throw TimeoutException('La solicitud para obtener la persona tardó demasiado.');
        },
      );

      if (response.statusCode == 200) {
        print('✅ Persona encontrada: ${response.body}');
        return json.decode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 404) {
        // Manejar el caso "No Encontrado" de forma más específica.
        print('ℹ️ Persona con ID $numeroIdentificacion no encontrada.');
        throw Exception('Persona no encontrada');
      } else {
        // Capturar otros errores del servidor.
        print('❌ Error del servidor al obtener persona: ${response.statusCode} - ${response.body}');
        throw Exception('Error al obtener persona: ${response.body}');
      }
    } catch (e) {
      // Captura errores de red, timeouts, o errores lanzados arriba.
      print('❌ Error en la llamada a getPersonaByNumero: $e');
      rethrow; // Propaga el error para que la UI pueda manejarlo.
    }
  }
}