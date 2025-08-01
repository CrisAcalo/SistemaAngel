import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN CENTRALIZADA
// Asegúrate de que la ruta sea correcta desde este archivo.
import '../config/api_config.dart';

class AsistenciaService {
  // 2. ELIMINA LA IP LOCAL. Ya no la necesitamos aquí.
  // static const String baseUrl = 'http://192.168.18.9:8001'; // <- Esta línea se va

  static Future<Map<String, dynamic>> registrarEntrada({
    required int idPersona,
    required int idRol,
    required int idPuesto,
    required String turno,
    String? observaciones,
  }) async {
    final response = await http.post(
      // 3. USA ApiConfig.baseUrl
      Uri.parse('${ApiConfig.baseUrl}/asistencia/entrada'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id_persona': idPersona,
        'id_rol': idRol,
        'id_puesto': idPuesto,
        'turno': turno,
        'observaciones': observaciones,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al registrar entrada: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> registrarSalida({
    required int idPersona,
    String? observaciones,
  }) async {
    final response = await http.put(
      // 3. USA ApiConfig.baseUrl
      Uri.parse('${ApiConfig.baseUrl}/asistencia/salida/$idPersona'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'observaciones': observaciones}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al registrar salida: ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> obtenerPuestos() async {
    try {
      // 3. USA ApiConfig.baseUrl
      print('Intentando obtener puestos de: ${ApiConfig.baseUrl}/puestos');

      bool conexion = await probarConexion();
      if (!conexion) {
        throw Exception('No hay conexión con el servidor');
      }

      final response = await http
          .get(
            // 3. USA ApiConfig.baseUrl
            Uri.parse('${ApiConfig.baseUrl}/puestos'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print('Timeout al intentar obtener puestos');
              throw TimeoutException('La conexión tardó demasiado');
            },
          );

      print('Código de respuesta: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        final result = List<Map<String, dynamic>>.from(data);
        print('Puestos obtenidos: $result');
        return result;
      } else {
        print('Error del servidor: ${response.statusCode} - ${response.body}');
        throw Exception(
          'Error del servidor: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error al obtener puestos: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> obtenerHistorialRegistros(
    int idPersona,
  ) async {
    try {
      print('🔄 Obteniendo historial de registros para persona $idPersona');
      final response = await http.get(
        // 3. USA ApiConfig.baseUrl
        Uri.parse('${ApiConfig.baseUrl}/asistencia/?persona_id=$idPersona'),
        headers: {'Content-Type': 'application/json'},
      );
      
      // ... (el resto de la función no cambia)
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        var registros = List<Map<String, dynamic>>.from(data);
        registros.sort((a, b) {
          var dateA = DateTime.parse(a['fecha_hora_entrada']);
          var dateB = DateTime.parse(b['fecha_hora_entrada']);
          return dateB.compareTo(dateA);
        });
        return registros;
      } else {
        throw Exception('Error al obtener historial: ${response.body}');
      }
    } catch (e) {
      print('❌ Error al obtener historial: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> obtenerRegistroActivo(
    int idPersona,
  ) async {
    try {
      print('🔄 Obteniendo registro activo para persona $idPersona');
      final response = await http.get(
        // 3. USA ApiConfig.baseUrl
        Uri.parse('${ApiConfig.baseUrl}/asistencia/?persona_id=$idPersona'),
        headers: {'Content-Type': 'application/json'},
      );
      // ... (el resto de la función no cambia)
      if (response.statusCode == 200) {
        final List<dynamic> registros = jsonDecode(response.body);
        try {
          final registroActivo = registros.firstWhere(
            (registro) => registro['fecha_hora_salida'] == null,
          );
          return Map<String, dynamic>.from(registroActivo);
        } on StateError {
          return <String, dynamic>{};
        }
      } else {
        throw Exception(
          'No se pudo obtener el registro activo: ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error al obtener registro activo: $e');
      rethrow;
    }
  }

  static Future<bool> probarConexion() async {
    try {
      // 3. USA ApiConfig.baseUrl
      print('🔍 Probando conexión a: ${ApiConfig.baseUrl}');
      final response = await http
          .get(Uri.parse(ApiConfig.baseUrl)) // <- Usa la configuración aquí también
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              print('⏰ Timeout en prueba de conexión');
              throw TimeoutException('La conexión tardó demasiado');
            },
          );
      print('📡 Respuesta: ${response.statusCode} - ${response.body}');
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error en prueba de conexión: $e');
      return false;
    }
  }
}