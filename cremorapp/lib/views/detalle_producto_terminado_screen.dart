import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import '../services/bodega_service.dart';
import '../controllers/current_user_controller.dart';

class DetalleProductoTerminadoScreen extends StatefulWidget {
  final int idProducto;
  final String nombreProducto;

  const DetalleProductoTerminadoScreen({
    Key? key,
    required this.idProducto,
    required this.nombreProducto,
  }) : super(key: key);

  @override
  _DetalleProductoTerminadoScreenState createState() =>
      _DetalleProductoTerminadoScreenState();
}

class _DetalleProductoTerminadoScreenState extends State<DetalleProductoTerminadoScreen> {
  Future<Map<String, dynamic>>? _stockDetalladoFuture;

  @override
  void initState() {
    super.initState();
    _cargarDetalles();
  }

  void _cargarDetalles() {
    if (!mounted) return;
    setState(() {
      _stockDetalladoFuture = BodegaService.getStockDetalladoProducto(widget.idProducto);
    });
  }

  void _abrirDialogoDespacho(Map<String, dynamic> detalle) async {
    final bool? seRealizoDespacho = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DespachoDialog(detalle: detalle),
    );

    // Si el despacho fue exitoso (el diálogo devolvió 'true'), recargamos esta misma pantalla
    if (seRealizoDespacho == true && mounted) {
      _cargarDetalles();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreProducto)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _stockDetalladoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar datos: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!['desglose_por_lote'].isEmpty) {
            return const Center(child: Text('No hay stock disponible para este producto.'));
          }
          
          final data = snapshot.data!;
          final List<dynamic> desglose = data['desglose_por_lote'];
          final total = data['stock_total'];

          return RefreshIndicator(
            onRefresh: () async => _cargarDetalles(),
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Stock Total Disponible: $total unidades',
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                const Divider(),
                ...desglose.map((detalle) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text('Lote: ${detalle['numero_lote']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Destinatario: ${detalle['destinatario']}\nProducido: ${detalle['cantidad_producida']} uds.'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${detalle['stock_restante']}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.green.shade800)),
                          const Text('Disponibles'),
                        ],
                      ),
                      onTap: () => _abrirDialogoDespacho(detalle),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DespachoDialog extends StatefulWidget {
  final Map<String, dynamic> detalle;

  const _DespachoDialog({required this.detalle});

  @override
  State<_DespachoDialog> createState() => _DespachoDialogState();
}

class _DespachoDialogState extends State<_DespachoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _notasController = TextEditingController();
  String _motivoSeleccionado = 'VENTA';
  bool _isSubmitting = false;

  final List<String> _motivos = ['VENTA', 'MERMA', 'MUESTRA', 'DEVOLUCION', 'AJUSTE'];

  @override
  void dispose() {
    _cantidadController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    
    setState(() => _isSubmitting = true);

    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No se encontró usuario.')));
      setState(() => _isSubmitting = false);
      return;
    }

    try {
      await BodegaService.registrarDespacho(
        idDetalleLote: widget.detalle['id_detalle'],
        cantidad: int.parse(_cantidadController.text),
        motivo: _motivoSeleccionado,
        idPersona: currentUser.idPersona,
        notas: _notasController.text,
      );
      if (!mounted) return;
      // --- ¡ESTA ES LA LÍNEA CRUCIAL PARA LA PANTALLA ANTERIOR! ---
      Navigator.of(context).pop(true); // Cierra el diálogo y devuelve 'true' para indicar éxito
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al despachar: $e'), backgroundColor: Colors.red));
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int stockDisponible = widget.detalle['stock_restante'];

    return AlertDialog(
      title: Text('Despachar del Lote ${widget.detalle['numero_lote']}'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Destinatario: ${widget.detalle['destinatario']}'),
              Text('Stock Disponible: $stockDisponible unidades', style: const TextStyle(fontWeight: FontWeight.bold)),
              const Divider(height: 20),
              TextFormField(
                controller: _cantidadController,
                decoration: const InputDecoration(labelText: 'Cantidad a Despachar *', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese una cantidad.';
                  final cantidad = int.tryParse(value);
                  if (cantidad == null || cantidad <= 0) return 'Ingrese un número válido.';
                  if (cantidad > stockDisponible) return 'No puede despachar más del stock disponible.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _motivoSeleccionado,
                decoration: const InputDecoration(labelText: 'Motivo del Despacho *', border: OutlineInputBorder()),
                items: _motivos.map((motivo) => DropdownMenuItem(value: motivo, child: Text(motivo))).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _motivoSeleccionado = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(labelText: 'Notas (Opcional)', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false), // Devuelve false al cancelar
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text('Despachar'),
        ),
      ],
    );
  }
}