import 'package:flutter/material.dart';
import '../models/produccion_helados_models.dart';
import '../services/produccion_helados_service.dart';
import '../controllers/current_user_controller.dart';
// Importa aquí tus diálogos si los haces en archivos separados

class ProduccionHeladosScreen extends StatefulWidget {
  const ProduccionHeladosScreen({Key? key}) : super(key: key);

  @override
  _ProduccionHeladosScreenState createState() => _ProduccionHeladosScreenState();
}

class _ProduccionHeladosScreenState extends State<ProduccionHeladosScreen> {
  bool _isLoading = true;
  ProcesoHelados? _procesoActivo;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProcesoActivo();
  }

  Future<void> _cargarProcesoActivo() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final proceso = await ProduccionHeladosService.getProcesoActivo();
      if (mounted) setState(() => _procesoActivo = proceso);
    } catch (e) {
      if (mounted) setState(() => _error = 'Error al cargar: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- MANEJADORES DE ACCIONES ---
  Future<void> _handleIniciarFase1() async {
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) return;
    
    // 1. Pedir litros de leche
    final double? lecheLitros = await showDialog<double>(
      context: context,
      builder: (context) => _SimpleInputDialog(
        title: 'Iniciar Fase 1: Leche',
        labelText: 'Litros de Leche Ingresada',
      ),
    );

    if (lecheLitros == null || !mounted) return;

    // 2. Llamar al service
    try {
      await ProduccionHeladosService.iniciarFase1(
        idPersona: currentUser.idPersona,
        lecheLitros: lecheLitros,
      );
      _cargarProcesoActivo(); // Recargar estado
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _handleAvanzarFase(String fase) async {
    if (_procesoActivo == null) return;
    try {
      await ProduccionHeladosService.avanzarFase(_procesoActivo!.idProduccion, fase);
      _cargarProcesoActivo();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }
  
  Future<void> _handleFinalizarFase2() async {
    // 1. Pedir insumos consumidos
    // Este diálogo sería más complejo, te doy un esqueleto
    // final List<InsumoConsumido>? insumos = await showDialog(...);
    // if (insumos == null || !mounted) return;
    
    // 2. Llamar al service
    // await ProduccionHeladosService.finalizarFase2(_procesoActivo!.idProduccion, insumos);
    // _cargarProcesoActivo();
    
    // SIMULACIÓN (reemplazar con diálogo real)
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulando finalización de Fase 2...')));
    await _handleAvanzarFase('finalizar-fase-2');
  }
  
  Future<void> _handleFinalizarProceso() async {
    // 1. Pedir detalles de producción final
    // Este diálogo también sería complejo
    // final FinalizarProcesoPayload? payload = await showDialog(...);
    // if (payload == null || !mounted) return;
    
    // 2. Llamar al service
    // await ProduccionHeladosService.finalizarProceso(_procesoActivo!.idProduccion, payload);
    // _cargarProcesoActivo();

    // SIMULACIÓN (reemplazar con diálogo real)
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulando finalización de TODO el proceso...')));
    await ProduccionHeladosService.avanzarFase(_procesoActivo!.idProduccion, 'finalizar-proceso-completo-simulado'); // Endpoint simulado
    _cargarProcesoActivo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Producción de Helados')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatusCard(),
                        const SizedBox(height: 32),
                        _buildActionArea(),
                      ],
                    ),
                  ),
                ),
    );
  }

  // --- WIDGETS DE UI ---
  Widget _buildStatusCard() {
    if (_procesoActivo == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.play_circle_outline, color: Colors.green),
          title: Text('Listo para Iniciar'),
          subtitle: Text('No hay ningún proceso de helados activo.'),
        ),
      );
    }
    return Card(
      child: ListTile(
        leading: Icon(Icons.sync, color: Colors.blue.shade700),
        title: Text('Proceso #${_procesoActivo!.idProduccion} en Curso'),
        subtitle: Text('Estado actual: ${_procesoActivo!.estado}'),
      ),
    );
  }

  Widget _buildActionArea() {
    final estado = _procesoActivo?.estado;
    
    switch (estado) {
      case null:
        return ElevatedButton.icon(onPressed: _handleIniciarFase1, icon: const Icon(Icons.play_arrow), label: const Text('Iniciar Producción (Fase 1)'));
      case 'FASE_1_INICIADA':
        return ElevatedButton.icon(onPressed: () => _handleAvanzarFase('finalizar-fase-1'), icon: const Icon(Icons.check), label: const Text('Finalizar Ingreso de Leche'));
      case 'FASE_1_FINALIZADA':
        return ElevatedButton.icon(onPressed: () => _handleAvanzarFase('iniciar-fase-2'), icon: const Icon(Icons.blender), label: const Text('Iniciar Mezcla (Fase 2)'));
      case 'FASE_2_INICIADA':
        return ElevatedButton.icon(onPressed: _handleFinalizarFase2, icon: const Icon(Icons.check), label: const Text('Finalizar Mezcla y Registrar Insumos'));
      case 'FASE_2_FINALIZADA':
         return ElevatedButton.icon(onPressed: () => _handleAvanzarFase('iniciar-fase-3'), icon: const Icon(Icons.ac_unit), label: const Text('Iniciar Producción en Máquinas (Fase 3)'));
      case 'FASE_3_INICIADA':
         return ElevatedButton.icon(onPressed: _handleFinalizarProceso, icon: const Icon(Icons.flag), label: const Text('Finalizar Proceso Completo'));
      default:
        return const Text('El proceso ha finalizado o está en un estado desconocido.');
    }
  }
}

// --- DIÁLOGO SIMPLE PARA ENTRADA DE DATOS ---
class _SimpleInputDialog extends StatefulWidget {
  final String title;
  final String labelText;
  const _SimpleInputDialog({required this.title, required this.labelText});

  @override
  __SimpleInputDialogState createState() => __SimpleInputDialogState();
}

class __SimpleInputDialogState extends State<_SimpleInputDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          decoration: InputDecoration(labelText: widget.labelText),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (value) => (value == null || value.isEmpty || double.tryParse(value) == null || double.parse(value) <= 0) ? 'Ingrese un número válido' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(double.parse(_controller.text));
            }
          },
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}