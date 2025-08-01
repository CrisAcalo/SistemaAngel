// lib/services/bodega_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart'; // Asegúrate que la ruta sea correcta
import '../models/articulo_general.dart'; // Asegúrate que la ruta sea correcta

class BodegaService {
  
  // --- ENDPOINTS DE VISTA DE STOCK ---

  static Future<Map<String, List<Map<String, dynamic>>>> getStockUnificado() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/vista-bodega/stock-total');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return {
          'bodega_general': (data['bodega_general'] as List).cast<Map<String, dynamic>>(),
          'bodega_produccion': (data['bodega_produccion'] as List).cast<Map<String, dynamic>>(),
        };
      } else {
        throw Exception('Error al cargar la vista de bodega. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al obtener stock: $e');
    }
  }

  static Future<Map<String, dynamic>> getStockDetalladoProducto(int idProducto) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/vista-bodega/stock-produccion/$idProducto');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Error al cargar el stock detallado. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al obtener stock detallado: $e');
    }
  }

  // --- ENDPOINTS DE MOVIMIENTOS Y DESPACHOS ---

  static Future<void> registrarMovimiento({
    required int idArticulo,
    required double cantidad,
    required String descripcion,
    required int idPersona,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bodega-general/movimientos');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'id_articulo': idArticulo,
          'cantidad': cantidad,
          'descripcion': descripcion,
          'id_persona_responsable': idPersona,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Error al registrar el movimiento. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al registrar movimiento: $e');
    }
  }
  
  static Future<void> registrarDespacho({
    required int idDetalleLote,
    required int cantidad,
    required String motivo,
    required int idPersona,
    String? notas,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/despachos-produccion/');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'id_detalle_lote': idDetalleLote,
          'cantidad': cantidad,
          'motivo': motivo,
          'id_persona_responsable': idPersona,
          'notas': notas,
        }),
      );
      if (response.statusCode != 201) {
        throw Exception('Error al registrar el despacho. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al registrar despacho: $e');
    }
  }

  // --- ENDPOINTS DEL CATÁLOGO DE ARTÍCULOS ---
  
  static Future<List<Map<String, dynamic>>> getArticulos() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bodega-general/articulos');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error al cargar artículos. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al obtener artículos: $e');
    }
  }

  static Future<void> crearArticulo(ArticuloGeneral articulo) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bodega-general/articulos');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(articulo.toJson()),
      );
      if (response.statusCode != 201) {
        throw Exception('Error al crear el artículo. Código: ${response.statusCode}. Detalle: ${response.body}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al crear artículo: $e');
    }
  }
  
  static Future<void> actualizarArticulo(int id, ArticuloGeneral articulo) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bodega-general/articulos/$id');
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(articulo.toJson()),
      );
      if (response.statusCode != 200) {
        throw Exception('Error al actualizar el artículo. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al actualizar artículo: $e');
    }
  }

  static Future<void> eliminarArticulo(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/bodega-general/articulos/$id');
    try {
      final response = await http.delete(url);
      if (response.statusCode != 204) { // 204 No Content
        throw Exception('Error al eliminar el artículo. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión al eliminar artículo: $e');
    }
  }
}