import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../services/reemplazo_service.dart';
import '../services/persona_service.dart';
import '../controllers/current_user_controller.dart';
import '../utils/drawer_items_helper.dart';
import '../utils/icons.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_bar_with_settings.dart';

class ReemplazoScreen extends StatefulWidget {
  const ReemplazoScreen({Key? key}) : super(key: key);

  @override
  _ReemplazoScreenState createState() => _ReemplazoScreenState();
}

class _ReemplazoScreenState extends State<ReemplazoScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  String? _tipoPersona;
  final TextEditingController _cedulaController = TextEditingController();
  final TextEditingController _nombreController = TextEditingController();
  String? _motivo;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  List<dynamic> _historial = [];
  bool _loading = true;
  bool _submitting = false;

  final List<String> _tiposPersona = ['Interna', 'Externa'];
  final List<String> _motivosOpc = [
    'Día de descanso',
    'Vacaciones',
    'Incapacidad médica',
    'Permiso especial',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
    _loadHistorial();
  }

  @override
  void dispose() {
    _timer.cancel();
    _cedulaController.dispose();
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _loadHistorial() async {
    setState(() => _loading = true);
    final user = CurrentUserController.currentUser;
    if (user != null) {
      try {
        final data = await ReemplazoService.obtenerReemplazos(user.idPersona);
        // Ordenar por id_reemplazo descendente para mostrar primero el último registro
        data.sort((a, b) {
          final ia = a['id_reemplazo'] as int;
          final ib = b['id_reemplazo'] as int;
          return ib.compareTo(ia);
        });
        setState(() {
          _historial = data;
          _loading = false;
        });
      } catch (e) {
        setState(() => _loading = false);
        // Puedes añadir un SnackBar aquí si quieres notificar el error de carga
      }
    }
  }

  // --- FUNCIÓN CORREGIDA ---
  // Ahora se llama _pickDate y solo usa el DatePicker, no el TimePicker.
  Future<void> _pickDate({required bool isStart}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    // Ya no se pide la hora. El objeto 'date' es un DateTime con la hora en 00:00:00.
    // Esto es lo que el backend puede interpretar correctamente como una fecha.
    setState(() {
      if (isStart) {
        _fechaInicio = date;
      } else {
        _fechaFin = date;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) return const SizedBox.shrink();
    final baseItems = [
      DrawerItem(
        titleKey: 'dashboard',
        icon: AppIcons.home,
        route: currentUser.getRolRoute(),
      ),
      DrawerItem(
        titleKey: 'profile',
        icon: AppIcons.profile,
        route: '/profile',
      ),
      DrawerItem(titleKey: 'logout', icon: AppIcons.logout, route: '/login'),
    ];
    final drawerItems = insertRegisterItems(baseItems, context, currentUser);
    return Scaffold(
      appBar: const AppBarWithSettings(
        title: 'Reemplazo',
        titleKey: 'Reemplazo',
      ),
      drawer: AppDrawer(currentRoute: '/reemplazo', items: drawerItems),
      body: RefreshIndicator(
        onRefresh: _loadHistorial,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Reloj con estilo
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'Hora Actual',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('HH:mm:ss').format(_now),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'Registra tus reemplazos',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Tipo Persona
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Persona de reemplazo',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        _tiposPersona
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    value: _tipoPersona,
                    onChanged: (v) {
                      setState(() {
                        _tipoPersona = v;
                        if (v == 'Interna') _nombreController.clear();
                      });
                    },
                    validator: (v) => v == null ? 'Selecciona tipo' : null,
                  ),
                  const SizedBox(height: 20),
                  // Reemplazar el campo Cédula con búsqueda
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cedulaController,
                          decoration: const InputDecoration(
                            labelText: 'Cédula de reemplazo',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (v) async {
                            if (_tipoPersona == 'Interna' && v.isNotEmpty) {
                              try {
                                final persona =
                                    await PersonaService.getPersonaByNumero(v);
                                setState(() {
                                  _nombreController.text =
                                      '${persona['nombres']} ${persona['apellidos']}';
                                });
                              } catch (_) {
                                setState(() {
                                  _nombreController.clear();
                                });
                              }
                            }
                          },
                          validator:
                              (v) =>
                                  (v == null || v.isEmpty)
                                      ? 'Ingresa cédula'
                                      : null,
                        ),
                      ),
                      _tipoPersona == 'Interna'
                          ? IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () async {
                              final v = _cedulaController.text;
                              if (v.isNotEmpty) {
                                try {
                                  final persona =
                                      await PersonaService.getPersonaByNumero(
                                        v,
                                      );
                                  setState(() {
                                    _nombreController.text =
                                        '${persona['nombres']} ${persona['apellidos']}';
                                  });
                                } catch (_) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Persona no encontrada'),
                                    ),
                                  );
                                }
                              }
                            },
                          )
                          : const SizedBox.shrink(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Nombre
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      border: OutlineInputBorder(),
                    ),
                    enabled: _tipoPersona == 'Externa',
                    validator: (v) {
                      if (_tipoPersona == 'Externa' &&
                          (v == null || v.isEmpty)) {
                        return 'Ingresa nombre';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  // Motivo
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Motivo',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        _motivosOpc
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    value: _motivo,
                    onChanged: (v) => setState(() => _motivo = v),
                    validator: (v) => v == null ? 'Selecciona motivo' : null,
                  ),
                  const SizedBox(height: 20),
                  // Fecha Inicio y Fin
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            // --- CAMBIO EN UI ---
                            onPressed: () => _pickDate(isStart: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: Text(
                              _fechaInicio == null
                                  ? 'Fecha Inicio'
                                  : DateFormat('dd/MM/yyyy').format(_fechaInicio!), // Formato sin hora
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            // --- CAMBIO EN UI ---
                            onPressed: () => _pickDate(isStart: false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: Text(
                              _fechaFin == null
                                  ? 'Fecha Fin'
                                  : DateFormat('dd/MM/yyyy').format(_fechaFin!), // Formato sin hora
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Guardar
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _onSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child:
                          _submitting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                'Guardar reemplazo',
                                style: TextStyle(fontSize: 18),
                              ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(thickness: 1),
                  ),
                  const Text(
                    'Historial de Reemplazos',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Historial ListView
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _historial.length,
                        itemBuilder: (context, i) {
                          final r = _historial[i];
                          // El parseo del historial seguirá funcionando porque el backend
                          // devuelve fechas completas.
                          final inicio = DateTime.parse(r['fecha_inicio']);
                          final fin = DateTime.parse(r['fecha_fin']);
                          final estado = r['estado'] as String? ?? '';
                          final tipoRaw = r['tipo_reemplazo'] as String? ?? '';
                          final tipoLabel =
                              tipoRaw == 'INTERNO' ? 'Interna' : 'Externa';

                          late String identificacion;
                          late String nombre;
                          if (tipoRaw == 'INTERNO' && r['persona_reemplazo'] != null) {
                            final persona =
                                r['persona_reemplazo'] as Map<String, dynamic>;
                            identificacion =
                                persona['numero_identificacion']?.toString() ?? 'N/A';
                            nombre =
                                '${persona['nombres']} ${persona['apellidos']}'
                                    .trim();
                          } else {
                            identificacion =
                                r['contacto_externo'] as String? ?? '';
                            nombre = r['nombre_externo'] as String? ?? '';
                          }

                          final cancelable =
                              estado == 'ACTIVO' &&
                              DateTime.now().isBefore(fin);
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Inicio: ${DateFormat('dd/MM/yyyy').format(inicio)}',
                                  ),
                                  Text(
                                    'Fin: ${DateFormat('dd/MM/yyyy').format(fin)}',
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Tipo: $tipoLabel'),
                                  Text('Identificación: $identificacion'),
                                  Text('Nombre: $nombre'),
                                  Text('Motivo: ${r['motivo']}'),
                                  Text(
                                    'Estado: $estado',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          estado == 'ACTIVO'
                                              ? Colors.green
                                              : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              trailing:
                                  cancelable
                                      ? TextButton(
                                        onPressed: () async {
                                          final confirmed = await showDialog<
                                            bool
                                          >(
                                            context: context,
                                            builder:
                                                (context) => AlertDialog(
                                                  title: const Text(
                                                    'Confirmar',
                                                  ),
                                                  content: const Text(
                                                    '¿Estás seguro de cancelar este reemplazo?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed:
                                                          () => Navigator.of(
                                                            context,
                                                          ).pop(false),
                                                      child: const Text('No'),
                                                    ),
                                                    TextButton(
                                                      onPressed:
                                                          () => Navigator.of(
                                                            context,
                                                          ).pop(true),
                                                      child: const Text('Sí'),
                                                    ),
                                                  ],
                                                ),
                                          );
                                          if (confirmed == true) {
                                            await ReemplazoService.cancelarReemplazo(
                                              r['id_reemplazo'] as int,
                                            );
                                            await _loadHistorial();
                                          }
                                        },
                                        child: const Text(
                                          'Cancelar',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      )
                                      : null,
                            ),
                          );
                        },
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    
    if (_fechaInicio == null || _fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona fecha de inicio y fin')),
      );
      setState(() => _submitting = false);
      return;
    }

    final user = CurrentUserController.currentUser;
    if (user != null) {
      try {
        await ReemplazoService.registrarReemplazo(
          idPersonaReemplazada: user.idPersona,
          tipoPersona: _tipoPersona!,
          cedulaReemplazo: _cedulaController.text,
          nombreReemplazo: _nombreController.text,
          motivo: _motivo!,
          inicio: _fechaInicio!, // El objeto ya no tiene hora, el servicio lo manejará bien.
          fin: _fechaFin!,     // El objeto ya no tiene hora, el servicio lo manejará bien.
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reemplazo guardado con éxito')),
        );

        await _loadHistorial();
        
        // Limpiar el formulario de manera más robusta
        _formKey.currentState?.reset();
        setState(() {
          _tipoPersona = null;
          _cedulaController.clear();
          _nombreController.clear();
          _motivo = null;
          _fechaInicio = null;
          _fechaFin = null;
        });

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar reemplazo: $e')),
        );
      } finally {
        setState(() => _submitting = false);
      }
    } else {
       setState(() => _submitting = false);
    }
  }
}