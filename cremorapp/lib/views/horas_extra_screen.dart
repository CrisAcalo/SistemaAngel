import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../services/hora_extra_service.dart';
import '../services/asistencia_service.dart';
import '../controllers/current_user_controller.dart';
import '../utils/drawer_items_helper.dart';
import '../utils/icons.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_bar_with_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HorasExtraScreen extends StatefulWidget {
  const HorasExtraScreen({Key? key}) : super(key: key);

  @override
  _HorasExtraScreenState createState() => _HorasExtraScreenState();
}

class _HorasExtraScreenState extends State<HorasExtraScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  bool _isRunning = false;
  DateTime? _startTime;
  DateTime? _endTime;
  String? _motivo;
  String? _puesto;
  String? _tipo;

  final List<String> _motivos = [
    'Aumento de produccion',
    'Falta de personal',
    'Trabajo urgente',
    'Otro',
  ];
  final List<String> _tipos = ['Normales', 'Extraordinarias'];
  // Eliminado lista de puestos, solo se utiliza el mapa
  Map<String, String> _puestosMap = {};
  List<dynamic> _historial = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOngoing();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
    _loadPuestos();
    _loadHistorial();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _loadPuestos() async {
    final puestos = await AsistenciaService.obtenerPuestos();
    setState(() {
      _puestosMap = Map.fromEntries(
        puestos.map(
          (p) => MapEntry(p['id_puesto'].toString(), p['descripcion']),
        ),
      );
    });
  }

  Future<void> _loadHistorial() async {
    setState(() => _loading = true);
    final user = CurrentUserController.currentUser;
    if (user != null) {
      final data = await HoraExtraService.obtenerHorasExtras(user.idPersona);
      // Ordenar de más reciente a más antiguo
      data.sort((a, b) {
        final da = DateTime.parse(a['fecha_hora_inicio']);
        final db = DateTime.parse(b['fecha_hora_inicio']);
        return db.compareTo(da);
      });
      setState(() {
        _historial = data;
        _loading = false;
      });
    }
  }

  Future<void> _onStart() async {
    if (_motivo == null || _puesto == null || _tipo == null) return;
    setState(() {
      _isRunning = true;
      _startTime = DateTime.now();
    });
    // Agregar entrada provisional en historial
    if (_startTime != null) {
      setState(() {
        _historial.insert(0, {
          'fecha_hora_inicio': _startTime!.toIso8601String(),
          'fecha_hora_fin': _startTime!.toIso8601String(),
          'motivo': _motivo,
          'estado': 'PENDIENTE',
        });
      });
    }
    // Guardar proceso activo
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('h_extra_running', true);
    await prefs.setString('h_extra_motivo', _motivo!);
    await prefs.setString('h_extra_puesto', _puesto!);
    await prefs.setString('h_extra_tipo', _tipo!);
    await prefs.setString('h_extra_startTime', _startTime!.toIso8601String());
  }

  Future<void> _onFinish() async {
    if (!_isRunning || _startTime == null) return;
    setState(() {
      _endTime = DateTime.now();
    });
    final user = CurrentUserController.currentUser;
    if (user != null) {
      await HoraExtraService.registrarHoraExtra(
        idPersona: user.idPersona,
        idPuesto: int.parse(_puesto!),
        motivo: _motivo!,
        inicio: _startTime!,
        fin: _endTime!,
      );
      await _loadHistorial();
      // Actualizar entrada provisional a finalizado
      setState(() {
        for (var entry in _historial) {
          if (entry['estado'] == 'PENDIENTE' &&
              entry['fecha_hora_inicio'] == _startTime!.toIso8601String()) {
            entry['fecha_hora_fin'] = _endTime!.toIso8601String();
            entry['estado'] = 'FINALIZADO';
            break;
          }
        }
      });
      // Limpiar proceso almacenado
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('h_extra_running');
      await prefs.remove('h_extra_motivo');
      await prefs.remove('h_extra_puesto');
      await prefs.remove('h_extra_tipo');
      await prefs.remove('h_extra_startTime');
    }
    setState(() {
      _isRunning = false;
      _startTime = null;
      _endTime = null;
    });
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return const SizedBox.shrink();
    }
    // Construir menú lateral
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
        title: 'Horas extra',
        titleKey: 'Horas extra',
      ),
      drawer: AppDrawer(currentRoute: '/horas-extras', items: drawerItems),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadPuestos();
          await _loadHistorial();
        },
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
                        Text(
                          DateFormat('HH:mm:ss').format(_now),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Registra tus horas extra',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Motivo
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Motivo',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        _motivos
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    value: _motivo,
                    onChanged: (v) => setState(() => _motivo = v),
                    validator: (v) => v == null ? 'Selecciona un motivo' : null,
                  ),
                  const SizedBox(height: 20),
                  // Puesto
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Puesto',
                          border: OutlineInputBorder(),
                        ),
                        items:
                            _puestosMap.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(e.value),
                                  ),
                                )
                                .toList(),
                        value: _puesto,
                        onChanged: (v) => setState(() => _puesto = v),
                        validator:
                            (v) => v == null ? 'Selecciona un puesto' : null,
                      ),
                  const SizedBox(height: 20),
                  // Tipo
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Tipo',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        _tipos
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    value: _tipo,
                    onChanged: (v) => setState(() => _tipo = v),
                    validator: (v) => v == null ? 'Selecciona un tipo' : null,
                  ),
                  const SizedBox(height: 20),
                  // Botones iniciar/finalizar
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isRunning ? null : _onStart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text('Iniciar'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isRunning ? _onFinish : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Finalizar'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(thickness: 1),
                  ),
                  const Text(
                    'Historial de Horas Extra',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Lista historial
                  ..._historial.map((r) {
                    final inicio = DateTime.parse(r['fecha_hora_inicio']);
                    final fin = DateTime.parse(r['fecha_hora_fin']);
                    final dur = fin.difference(inicio);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(
                          '${DateFormat('HH:mm').format(inicio)} - ${DateFormat('HH:mm').format(fin)}',
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Motivo: ${r['motivo']}'),
                            Text(
                              'Duración: ${dur.inHours}h ${dur.inMinutes.remainder(60)}m',
                            ),
                            // Mostrar estado del registro
                            Text(
                              'Estado: ${r['estado']}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    (r['estado'] == 'PENDIENTE'
                                        ? Colors.orange
                                        : Colors.green),
                              ),
                            ),
                            // Mostrar tipo de registro como Normales/Extraordinarias
                            Text(
                              'Tipo: ${r['tipo_registro'] == 'HORA' ? 'Extraordinarias' : 'Normales'}',
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Cargar proceso pendiente de SharedPreferences
  Future<void> _loadOngoing() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('h_extra_running') == true) {
      setState(() {
        _isRunning = true;
        _motivo = prefs.getString('h_extra_motivo');
        _puesto = prefs.getString('h_extra_puesto');
        _tipo = prefs.getString('h_extra_tipo');
        final ts = prefs.getString('h_extra_startTime');
        if (ts != null) _startTime = DateTime.parse(ts);
      });
    }
  }
}
