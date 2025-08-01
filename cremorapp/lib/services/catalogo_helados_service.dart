import 'dart:convert'; // No tenía error, pero es bueno confirmarlo
import 'package:http/http.dart' as http; // Corregido: 'package:http/http.dart'
import '../config/api_config.dart';

class CatalogoHeladosService {
  static Future<List<Map<String, dynamic>>> getProductos() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/catalogo-helados/'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.cast<Map<String, dynamic>>();
    }
    throw Exception('Error al cargar catálogo de helados');
  }
}