import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/produccion_helados_models.dart';

class ProduccionHeladosService {
  static const String _prefix = '/produccion-helados';

  static Future<ProcesoHelados?> getProcesoActivo() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}$_prefix/proceso-activo'));
    if (response.statusCode == 200) {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return body != null ? ProcesoHelados.fromJson(body) : null;
    }
    // Error mejorado
    throw Exception('Error al obtener proceso activo: [${response.statusCode}] ${response.body}');
  }

  static Future<ProcesoHelados> iniciarFase1({required int idPersona, required double lecheLitros}) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$_prefix/iniciar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_persona_responsable': idPersona, 'leche_ingresada_litros': lecheLitros}),
    );
    if (response.statusCode == 201) return ProcesoHelados.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    // Error mejorado
    throw Exception('Error al iniciar Fase 1: [${response.statusCode}] ${response.body}');
  }

  static Future<ProcesoHelados> avanzarFase(int idProduccion, String fase) async {
    final response = await http.put(Uri.parse('${ApiConfig.baseUrl}$_prefix/$idProduccion/$fase'));
    if (response.statusCode == 200) return ProcesoHelados.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    // Error mejorado
    throw Exception('Error al avanzar a $fase: [${response.statusCode}] ${response.body}');
  }

  // --- MÉTODO PROBLEMÁTICO, AHORA CON DEPURACIÓN ---
  static Future<ProcesoHelados> finalizarFase2(int idProduccion, List<InsumoConsumido> insumos) async {
    // 1. Preparamos el cuerpo de la petición en una variable
    final bodyData = {'insumos': insumos.map((i) => i.toJson()).toList()};
    final bodyJson = jsonEncode(bodyData);

    // 2. ¡LÍNEA DE DEBUG CLAVE! Imprimimos el JSON que vamos a enviar
    print('--- DEBUG FLUTTER ---');
    print('Enviando a /finalizar-fase-2:');
    print(bodyJson);
    print('---------------------');
    
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$_prefix/$idProduccion/finalizar-fase-2'),
      headers: {'Content-Type': 'application/json'},
      body: bodyJson, // Usamos la variable que creamos
    );

    if (response.statusCode == 200) {
      return ProcesoHelados.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    // 3. Error mejorado para dar más detalles si falla
    throw Exception('Error al finalizar Fase 2: [${response.statusCode}] ${response.body}');
  }
  
  static Future<ProcesoHelados> finalizarProceso(int idProduccion, FinalizarProcesoPayload payload) async {
    final bodyJson = jsonEncode(payload.toJson());

    print('--- DEBUG FLUTTER ---');
    print('Enviando a /finalizar-proceso:');
    print(bodyJson);
    print('---------------------');

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$_prefix/$idProduccion/finalizar-proceso'),
      headers: {'Content-Type': 'application/json'},
      body: bodyJson,
    );
    if (response.statusCode == 200) return ProcesoHelados.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    // Error mejorado
    throw Exception('Error al finalizar el proceso: [${response.statusCode}] ${response.body}');
  }
}