// lib/views/vista_bodega_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/bodega_service.dart';
import '../controllers/current_user_controller.dart';
import '../models/articulo_general.dart';
import '../widgets/app_drawer.dart';
import 'detalle_producto_terminado_screen.dart';

class VistaBodegaScreen extends StatefulWidget {
  const VistaBodegaScreen({Key? key}) : super(key: key);

  @override
  State<VistaBodegaScreen> createState() => _VistaBodegaScreenState();
}

class _VistaBodegaScreenState extends State<VistaBodegaScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _stockGeneral = [];
  List<Map<String, dynamic>> _stockProduccion = [];
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargarDatosBodega();
  }

  Future<void> _cargarDatosBodega() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _error = ''; });
    try {
      final stockData = await BodegaService.getStockUnificado();
      if (mounted) {
        setState(() {
          _stockGeneral = stockData['bodega_general']!;
          _stockProduccion = stockData['bodega_produccion']!;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al cargar los datos: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _abrirDialogoMovimiento() {
    if (_stockGeneral.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crea un artículo primero para poder registrar movimientos.'), backgroundColor: Colors.orange),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (context) => _RegistrarMovimientoDialog(
        articulos: _stockGeneral,
        onMovimientoRegistrado: _cargarDatosBodega,
      ),
    );
  }
  
  void _abrirDialogoCrearArticulo() {
    showDialog(
      context: context,
      builder: (context) => _CrearArticuloDialog(
        onArticuloCreado: _cargarDatosBodega,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vista de Bodega'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Crear Nuevo Artículo',
            onPressed: _abrirDialogoCrearArticulo,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: _cargarDatosBodega,
          ),
        ],
      ),
      // drawer: AppDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text(_error, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center)))
              : RefreshIndicator(
                  onRefresh: _cargarDatosBodega,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 80.0),
                    children: [
                      _buildSeccionBodega(
                        titulo: 'Bodega de Producción',
                        subtitulo: 'Productos terminados. Toca para ver desglose.',
                        items: _stockProduccion,
                        icono: Icons.bakery_dining_outlined,
                        esClicable: true,
                      ),
                      const SizedBox(height: 16),
                      _buildSeccionBodega(
                        titulo: 'Bodega General',
                        subtitulo: 'Materias primas, insumos y otros materiales.',
                        items: _stockGeneral,
                        icono: Icons.inventory_2_outlined,
                        esClicable: false,
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirDialogoMovimiento,
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Registrar Movimiento'),
        tooltip: 'Registrar entrada o salida de la Bodega General',
      ),
    );
  }

  Widget _buildSeccionBodega({
    required String titulo,
    required String subtitulo,
    required List<Map<String, dynamic>> items,
    required IconData icono,
    required bool esClicable,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: Icon(icono, color: Theme.of(context).primaryColor, size: 40),
            title: Text(titulo, style: Theme.of(context).textTheme.headlineSmall),
            subtitle: Text(subtitulo),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: Text('No hay artículos en esta bodega.')),
            )
          else
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final item = items[index];
                // CORRECCIÓN PARA MANEJAR STOCK NULO
                final double stock = (item['stock'] ?? 0).toDouble();
                return ListTile(
                  title: Text(item['nombre'] ?? 'Sin Nombre', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: esClicable ? null : Text('Categoría: ${item['categoria'] ?? 'N/A'}'),
                  onTap: esClicable ? () async {
                    final huboCambios = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => DetalleProductoTerminadoScreen(
                          idProducto: item['id'] ?? item['id_articulo'],
                          nombreProducto: item['nombre'],
                        ),
                      ),
                    );
                    if (huboCambios == true && mounted) {
                      _cargarDatosBodega();
                    }
                  } : null,
                  trailing: esClicable ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${stock.toStringAsFixed(0)} uds',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: stock > 0 ? Colors.black87 : Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ) : Text(
                    '${stock.toStringAsFixed(2)} ${item['unidad_consumo'] ?? item['unidad'] ?? 'N/A'}',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: stock > 10 ? Colors.green.shade800 : (stock > 0 ? Colors.orange.shade800 : Colors.red)),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// --- DIÁLOGO PARA REGISTRAR MOVIMIENTOS ---
class _RegistrarMovimientoDialog extends StatefulWidget {
  final List<Map<String, dynamic>> articulos;
  final VoidCallback onMovimientoRegistrado;
  const _RegistrarMovimientoDialog({ required this.articulos, required this.onMovimientoRegistrado });

  @override
  State<_RegistrarMovimientoDialog> createState() => _RegistrarMovimientoDialogState();
}

class _RegistrarMovimientoDialogState extends State<_RegistrarMovimientoDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedArticuloId;
  final _cantidadController = TextEditingController();
  final _descripcionController = TextEditingController();
  bool _esEntrada = true;
  bool _isSubmitting = false;

  late List<Map<String, dynamic>> _articulosUnicos;

  @override
  void initState() {
    super.initState();
    // CORRECCIÓN PARA MANEJAR IDs DUPLICADOS
    final idsVistos = <int>{};
    _articulosUnicos = widget.articulos.where((articulo) {
      final id = (articulo['id_articulo'] as num).toInt();
      return idsVistos.add(id);
    }).toList();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No se encontró usuario.')));
      return;
    }
    setState(() => _isSubmitting = true);
    double cantidad = double.parse(_cantidadController.text);
    if (!_esEntrada) cantidad = -cantidad;

    try {
      await BodegaService.registrarMovimiento(
        idArticulo: _selectedArticuloId!,
        cantidad: cantidad,
        descripcion: _descripcionController.text,
        idPersona: currentUser.idPersona,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onMovimientoRegistrado();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Movimiento registrado con éxito.'), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al registrar: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar Movimiento'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: _selectedArticuloId,
                isExpanded: true,
                hint: const Text('Seleccione un artículo *'),
                items: _articulosUnicos.map((articulo) {
                  return DropdownMenuItem<int>(
                    value: (articulo['id_articulo'] as num).toInt(),
                    child: Text(articulo['nombre'] ?? 'Sin Nombre', overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedArticuloId = value;
                  });
                },
                validator: (value) => value == null ? 'Debe seleccionar un artículo.' : null,
              ),
              const SizedBox(height: 20),
              ToggleButtons(
                isSelected: [_esEntrada, !_esEntrada],
                onPressed: _isSubmitting ? null : (index) => setState(() => _esEntrada = index == 0),
                borderRadius: BorderRadius.circular(8),
                selectedColor: Colors.white,
                color: Colors.grey.shade700,
                fillColor: _esEntrada ? Colors.green : Colors.red,
                constraints: BoxConstraints(minWidth: (MediaQuery.of(context).size.width - 150) / 2, minHeight: 40),
                children: const [Text('ENTRADA'), Text('SALIDA')],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cantidadController,
                decoration: const InputDecoration(labelText: 'Cantidad *', border: OutlineInputBorder()),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'La cantidad es requerida.';
                  if (double.tryParse(value) == null || double.parse(value) <= 0) return 'Ingrese un número positivo válido.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción / Motivo *', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'La descripción es requerida.' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3.0))
                : const Text('Registrar')),
      ],
    );
  }
}

// --- DIÁLOGO PARA CREAR NUEVOS ARTÍCULOS ---
class _CrearArticuloDialog extends StatefulWidget {
  final VoidCallback onArticuloCreado;
  const _CrearArticuloDialog({required this.onArticuloCreado});

  @override
  State<_CrearArticuloDialog> createState() => _CrearArticuloDialogState();
}

class _CrearArticuloDialogState extends State<_CrearArticuloDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  String? _selectedCategoria;
  String? _selectedUnidadAlmacen;
  String? _selectedUnidadConsumo;
  bool _isSubmitting = false;

  // CORRECCIÓN PARA EVITAR ERROR 422
  final List<String> _categoriasValidas = ['MATERIA_PRIMA', 'INSUMO_PRODUCCION', 'INSUMO_LIMPIEZA', 'OTROS'];
  final List<String> _unidadesValidas = ['Kilogramo', 'Gramo', 'Litro', 'Mililitro', 'Unidad'];

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final nuevoArticulo = ArticuloGeneral(
        nombre: _nombreController.text,
        descripcion: _descripcionController.text.isNotEmpty ? _descripcionController.text : null,
        categoria: _selectedCategoria!,
        unidadAlmacen: _selectedUnidadAlmacen!,
        unidadConsumo: _selectedUnidadConsumo!,
      );
      await BodegaService.crearArticulo(nuevoArticulo);
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onArticuloCreado();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Artículo creado con éxito.'),
        backgroundColor: Colors.green,
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error al crear el artículo: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crear Nuevo Artículo'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del artículo *', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'El nombre es requerido.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción (Opcional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategoria,
                decoration: const InputDecoration(labelText: 'Categoría *', border: OutlineInputBorder()),
                hint: const Text('Seleccione una categoría'),
                items: _categoriasValidas.map((String categoria) => DropdownMenuItem<String>(value: categoria, child: Text(categoria.replaceAll('_', ' ')))).toList(),
                onChanged: (newValue) => setState(() => _selectedCategoria = newValue),
                validator: (value) => value == null ? 'Debe seleccionar una categoría.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedUnidadAlmacen,
                decoration: const InputDecoration(labelText: 'Unidad de Almacenamiento *', border: OutlineInputBorder()),
                hint: const Text('Seleccione una unidad'),
                items: _unidadesValidas.map((String unidad) => DropdownMenuItem<String>(value: unidad, child: Text(unidad))).toList(),
                onChanged: (newValue) => setState(() => _selectedUnidadAlmacen = newValue),
                validator: (value) => value == null ? 'Debe seleccionar una unidad.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedUnidadConsumo,
                decoration: const InputDecoration(labelText: 'Unidad de Consumo *', border: OutlineInputBorder()),
                hint: const Text('Seleccione una unidad'),
                items: _unidadesValidas.map((String unidad) => DropdownMenuItem<String>(value: unidad, child: Text(unidad))).toList(),
                onChanged: (newValue) => setState(() => _selectedUnidadConsumo = newValue),
                validator: (value) => value == null ? 'Debe seleccionar una unidad.' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3.0))
              : const Text('Crear'),
        ),
      ],
    );
  }
}