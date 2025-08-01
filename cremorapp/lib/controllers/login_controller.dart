import 'dart:convert';
import 'package:http/http.dart' as http;

// 1. IMPORTA TU ARCHIVO DE CONFIGURACIÓN
// Asegúrate de que la ruta sea correcta desde tu archivo actual.
// Si `controllers` y `config` están en la misma carpeta `lib`, la ruta sería así:
import '../config/api_config.dart';

import '../models/user_model.dart';
import '../utils/validators.dart';
import './current_user_controller.dart';

class LoginController {
  String? validateIdentificacion(String? value) =>
      Validators.validateIdentificacion(value);
  String? validatePassword(String? value) => Validators.validatePassword(value);

  Future<(UserModel?, String?)> login(
    String identificacion,
    String password,
  ) async {
    try {
      // 2. USA LA VARIABLE DE CONFIGURACIÓN PARA CONSTRUIR LA URL
      // Usamos interpolación de strings para unir la URL base con el endpoint específico.
      final url = Uri.parse('${ApiConfig.baseUrl}/personas/login');

      // El resto de tu código permanece exactamente igual
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "numero_identificacion": identificacion,
          "password": password,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = UserModel.fromJson(data);
        CurrentUserController.setCurrentUser(user);
        return (user, null);
      } else {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('detail')) {
          return (null, data['detail'].toString());
        }
        return (null, 'Error al iniciar sesión');
      }
    } catch (e) {
      return (null, 'Error de conexión: $e');
    }
  }
}