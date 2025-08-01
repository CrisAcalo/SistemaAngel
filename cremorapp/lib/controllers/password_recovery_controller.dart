import 'dart:convert';
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN
// De nuevo, asegúrate de que la ruta sea la correcta.
import '../config/api_config.dart';

class PasswordRecoveryController {
  Future<(Map<String, dynamic>?, String?)> buscarUsuario(
    String identificacion,
  ) async {
    try {
      // 2. CONSTRUYE LA URL USANDO ApiConfig.baseUrl
      final url = Uri.parse(
        '${ApiConfig.baseUrl}/personas/by-id/$identificacion',
      );
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (
          {'nombres': data['nombres'], 'apellidos': data['apellidos']},
          null,
        );
      } else {
        final data = jsonDecode(response.body);
        return (null, data['detail']?.toString() ?? 'Usuario no encontrado');
      }
    } catch (e) {
      return (null, 'Error de conexión: $e');
    }
  }

  Future<String?> cambiarPassword(
    String identificacion,
    String newPassword,
  ) async {
    try {
      // 3. HAZ LO MISMO PARA ESTE OTRO ENDPOINT
      final url = Uri.parse('${ApiConfig.baseUrl}/personas/reset-password');
      
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "numero_identificacion": identificacion,
          "new_password": newPassword,
        }),
      );

      if (response.statusCode == 200) {
        return null;
      } else {
        final data = jsonDecode(response.body);
        return data['detail']?.toString() ?? 'Error al cambiar la contraseña';
      }
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }
}