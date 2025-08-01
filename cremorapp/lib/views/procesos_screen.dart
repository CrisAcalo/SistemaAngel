import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../services/proceso_service.dart';
import '../controllers/current_user_controller.dart';
import '../widgets/app_drawer.dart';
import '../utils/icons.dart';
import '../utils/drawer_items_helper.dart';

// --- CAMBIO: Importamos los nuevos modelos para manejar los datos ---
import '../models/tipo_envase.dart';
import '../models/finalizacion_payload.dart';

class ProcesosScreen extends StatefulWidget {
  const ProcesosScreen({Key? key}) : super(key: key);

  @override
  State<ProcesosScreen> createState() => _ProcesosScreenState();
}

class _ProcesosScreenState extends State<ProcesosScreen> {
  // El código del Drawer no cambia
  List<DrawerItem> get baseItems => [
        DrawerItem(
            titleKey: 'dashboard', icon: AppIcons.home, route: '/jefe-nata'),
        DrawerItem(
            titleKey: 'profile', icon: AppIcons.profile, route: '/profile'),
        DrawerItem(
          titleKey: 'processes',
          icon: AppIcons.assignments,
          route: '/procesos',
        ),
        DrawerItem(titleKey: 'logout', icon: AppIcons.logout, route: '/login'),
      ];

  List<DrawerItem> get drawerItems {
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      });
      return baseItems;
    }
    return insertRegisterItems(baseItems, context, currentUser);
  }

  // --- Variables de estado ---
  int? selectedProcesoX;
  int? selectedProcesoY;
  bool isLoading = true;
  bool procesosCongelados = false;
  Map<String, dynamic>? ultimoProceso;
  List<Map<String, dynamic>> historialProcesos = [];
  int paginaActual = 1;
  int totalPaginas = 5;

  // --- CAMBIO: Nueva variable de estado para los envases ---
  List<TipoEnvase> _tiposDeEnvase = [];

  final procesosX = {
    1: 'Ingresar leche al tanque',
    2: 'Filtrar materia prima',
    3: 'Extracción inicial de nata',
    4: 'Homogeneización',
    5: 'Pasteurización',
    6: 'Enfriamiento y almacenamiento',
  };

  final procesosY = {
    1: 'Ingresar leche al tanque',
    2: 'Filtrar materia prima',
    3: 'Extracción inicial de nata',
    4: 'Homogeneización',
    5: 'Pasteurización',
    6: 'Enfriamiento y almacenamiento',
  };

  @override
  void initState() {
    super.initState();
    _cargarDatosIniciales();
  }

  // --- Carga de Datos ---
  Future<void> _cargarDatosIniciales() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      // Carga los tipos de envase una vez al inicio
      final envases = await ProcesoService.getTiposEnvase();
      if (!mounted) return;
      setState(() {
        _tiposDeEnvase = envases;
      });
      // Luego carga los datos de los procesos
      await _cargarDatosDeProcesos();
    } catch (e) {
      if (mounted) {
        _mostrarError('Error al cargar datos iniciales: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _cargarDatosDeProcesos() async {
    try {
      final ultimo = await ProcesoService.obtenerUltimoProceso();
      if (!mounted) return;

      final historial =
          await ProcesoService.listarProcesos(pagina: paginaActual);
      if (!mounted) return;

      setState(() {
        // Manejar el caso de que no haya ningún proceso
        ultimoProceso = ultimo.isNotEmpty ? ultimo : null;
        historialProcesos = historial;

        procesosCongelados =
            ultimo.isNotEmpty && ultimo['estado'] == 'En progreso';

        if (!procesosCongelados) {
          selectedProcesoX = null;
          selectedProcesoY = null;
        }
      });
    } catch (e) {
      if (mounted) {
        _mostrarError('Error al cargar datos de procesos: $e');
      }
    }
  }

  // --- Lógica de Procesos ---

  Future<void> _iniciarProceso() async {
    // 1. Validar errores que bloquean la acción.
    final mensajeError = _validarYObtenerMensajeError();
    if (mensajeError != null) {
      _mostrarError(mensajeError);
      return;
    }

    // 2. Validar secuencia y advertir si es necesario.
    final puedeContinuar = await _validarSecuenciaYAdvertir();
    if (!puedeContinuar || !mounted) {
      return; // El usuario decidió cancelar en el diálogo.
    }

    // 3. Si todas las validaciones pasan, proceder a crear el proceso.
    try {
      double lecheIngresada = 0;
      // Solo pedir leche si es el proceso 1 (para X o Y).
      if (selectedProcesoX == 1 || selectedProcesoY == 1) {
        final leche = await _mostrarDialogoIngresarLeche();
        if (leche == null) return; // Usuario canceló
        lecheIngresada = leche;
      }
      // Aquí es donde llamas a _crearProceso, que se comunica con tu servicio.
      // Asegúrate de que tu método _crearProceso pueda manejar un selectedProcesoY nulo.
      await _crearProceso(lecheIngresada);
    } catch (e) {
      _mostrarError('Error al iniciar el proceso: ${e.toString()}');
    }
  }

  Future<void> _crearProceso(double lecheIngresada) async {
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) return;

    try {
      await ProcesoService.iniciarProceso(
        idPersona: currentUser.idPersona,
        procesoX: selectedProcesoX!, // sabemos que no es nulo por la validación
        procesoY: selectedProcesoY, // puede ser nulo
        lecheIngresada: lecheIngresada,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Proceso iniciado con éxito')),
      );

      await _cargarDatosDeProcesos();
    } catch (e) {
      if (mounted) {
        _mostrarError('Error al iniciar proceso: $e');
      }
    }
  }

  // --- CAMBIO: El método ahora recibe el payload completo ---
  Future<void> _finalizarProceso(FinalizacionPayload payload) async {
    if (ultimoProceso == null) return;
    final currentUser = CurrentUserController.currentUser;
    if (currentUser == null) return;

    try {
      await ProcesoService.finalizarProcesoConLote(
        // --- CAMBIO: Usamos el nuevo nombre de campo de la API ---
        idProcesoNata: ultimoProceso!['id_proceso_nata'],
        idPersona: currentUser.idPersona,
        payload: payload,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Proceso finalizado con éxito')),
      );
      // Recargar los datos para reflejar el nuevo estado
      await _cargarDatosDeProcesos();
    } catch (e) {
      if (mounted) {
        _mostrarError('Error al finalizar proceso: $e');
      }
    }
  }

  // --- Diálogos y UI Helpers ---

  // --- CAMBIO: El diálogo de finalización ahora es un widget complejo ---
  // En tu archivo procesos_screen.dart, dentro de la clase _ProcesosScreenState

  Future<void> _mostrarDialogoFinalizarProceso() async {
    if (_tiposDeEnvase.isEmpty) {
      _mostrarError(
          'No se pudieron cargar los tipos de envase. Intente de nuevo.');
      await _cargarDatosIniciales();
      return;
    }

    // Asegúrate de que ultimoProceso no es nulo antes de mostrar el diálogo
    if (ultimoProceso == null) {
      _mostrarError('No hay un proceso activo para finalizar.');
      return;
    }

    final payload = await showDialog<FinalizacionPayload>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _FinalizarProcesoDialog(
        tiposDeEnvase: _tiposDeEnvase,
        // --- AÑADE ESTA LÍNEA ---
        procesoAFinalizar: ultimoProceso!,
      ),
    );

    if (payload != null) {
      await _finalizarProceso(payload);
    }
  }

  Future<double?> _mostrarDialogoIngresarLeche() async {
    String? lecheIngresada;
    double? resultado;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Ingresar cantidad de leche'),
        content: TextField(
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
          ],
          decoration: const InputDecoration(
            labelText: 'Cantidad en litros',
            suffixText: 'L',
          ),
          onChanged: (value) => lecheIngresada = value,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resultado = null;
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (lecheIngresada == null || lecheIngresada!.isEmpty) {
                // No es necesario mostrar snackbar, el validador del form lo haría mejor
                return;
              }
              resultado = double.parse(lecheIngresada!);
              Navigator.pop(context);
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    return resultado;
  }

  void _mostrarError(String mensaje) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? _validarYObtenerMensajeError() {
    // Regla 1: No se puede iniciar si ya hay un proceso en curso.
    if (ultimoProceso != null && ultimoProceso!['estado'] == 'En progreso') {
      return 'Ya hay un proceso en curso. Debe finalizarlo antes de iniciar uno nuevo.';
    }

    // Regla 2: El proceso X es obligatorio.
    if (selectedProcesoX == null) {
      return 'Por favor, seleccione un subproceso para X.';
    }

    // Regla 3: Si se selecciona Y, no puede ser igual a X.
    if (selectedProcesoY != null && selectedProcesoX == selectedProcesoY) {
      return 'No se pueden seleccionar los mismos subprocesos para X e Y.';
    }

    // Regla 4: Lógica específica para el PRIMER proceso de la historia.
    if (ultimoProceso == null) {
      // La condición para el error es: "X no es 1 Y ADEMÁS Y (si existe) no es 1".
      // Esto implementa la regla "Al menos uno de los dos debe ser 1".
      bool esXValido = selectedProcesoX == 1;
      // Y es válido si no se selecciona o si es 1.
      bool esYValido = selectedProcesoY == null || selectedProcesoY == 1;

      // Si ni X ni Y cumplen la regla de ser 1, hay un error.
      if (!esXValido && !esYValido) {
        return 'Para el primer proceso, X o Y debe ser 1.';
      }
    }

    // Si no se encontró ningún error, se devuelve null.
    return null;
  }

  Future<bool> _validarSecuenciaYAdvertir() async {
    // La advertencia de secuencia solo aplica si hay un proceso anterior finalizado.
    if (ultimoProceso == null || ultimoProceso!['estado'] != 'Finalizado') {
      // Si no hay proceso anterior o está en progreso, no hay secuencia que validar.
      return true;
    }

    final procesoXAnterior = ultimoProceso!['proceso_x'] as int;

    // Si Y no existió en el proceso anterior, no se calcula su secuencia.
    final procesoYAnterior = ultimoProceso!['proceso_y'] as int?;

    final siguienteXEsperado = procesoXAnterior == 6 ? 1 : procesoXAnterior + 1;

    int? siguienteYEsperado;
    if (procesoYAnterior != null) {
      siguienteYEsperado = procesoYAnterior == 6 ? 1 : procesoYAnterior + 1;
    }

    // La advertencia se muestra si X no sigue la secuencia, O si Y (si existe) no la sigue.
    bool xSigueSecuencia = selectedProcesoX == siguienteXEsperado;
    // Y sigue la secuencia si no se esperaba nada y no se seleccionó, O si coincide con lo esperado.
    bool ySigueSecuencia =
        (siguienteYEsperado == null && selectedProcesoY == null) ||
            (selectedProcesoY == siguienteYEsperado);

    if (!xSigueSecuencia || !ySigueSecuencia) {
      bool continuar = false;
      if (!mounted) return false;

      // Construye el mensaje de recomendación dinámicamente.
      String recomendacion = 'Se recomienda X=$siguienteXEsperado';
      if (siguienteYEsperado != null) {
        recomendacion += ' y Y=$siguienteYEsperado';
      }
      recomendacion += '.';

      await showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('¡Advertencia de Secuencia!'),
            content: Text(
                'El orden seleccionado no es el recomendado.\n$recomendacion\n\n'
                '¿Desea continuar de todos modos?'),
            actions: [
              TextButton(
                  onPressed: () {
                    continuar = false;
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancelar')),
              ElevatedButton(
                  onPressed: () {
                    continuar = true;
                    Navigator.of(context).pop();
                  },
                  child: const Text('Continuar')),
            ],
          );
        },
      );
      return continuar;
    }

    return true;
  }

  // --- Widgets de Construcción (Build) ---
  Widget _buildProcesoCard(String titulo, Map<int, String> procesos,
      int? selectedProceso, Function(int?) onSelect) {
    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  titulo.contains('X') ? Icons.call_split : Icons.merge_type,
                  color: titulo.contains('X') ? Colors.blue : Colors.green,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
              physics: const NeverScrollableScrollPhysics(),
              children: procesos.entries.map((entry) {
                final isSelected = selectedProceso == entry.key;
                return Material(
                  elevation: isSelected ? 4 : 1,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap:
                        procesosCongelados ? null : () => onSelect(entry.key),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? (titulo.contains('X')
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1))
                            : (procesosCongelados
                                ? Colors.grey[200]
                                : Colors.grey[50]),
                        border: Border.all(
                          color: isSelected
                              ? (titulo.contains('X')
                                  ? Colors.blue
                                  : Colors.green)
                              : Colors.grey[300]!,
                          width: isSelected ? 2.0 : 1.0,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${entry.key}',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? (titulo.contains('X')
                                            ? Colors.blue
                                            : Colors.green)
                                        : Colors.black45,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      entry.value
                                          .replaceAll(' X', '')
                                          .replaceAll(' Y', ''),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: isSelected
                                              ? Colors.black87
                                              : Colors.black54),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Icon(Icons.check_circle,
                                  color: titulo.contains('X')
                                      ? Colors.blue
                                      : Colors.green,
                                  size: 20),
                            ),
                          if (procesosCongelados && !isSelected)
                            Positioned(
                                top: 8,
                                left: 8,
                                child: Icon(Icons.lock,
                                    color: Colors.grey[400], size: 16)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUltimoProcesoCard() {
    if (ultimoProceso == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: Text('No hay registros de procesos aún.')),
        ),
      );
    }

    final fecha = DateTime.parse(ultimoProceso!['fecha']);
    final formatoFecha = DateFormat('dd/MM/yyyy HH:mm');
    // --- CAMBIO: Usamos los nuevos nombres de campos de la API ---
    final produccionKg = ultimoProceso!['produccion_kg_resumen'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Último Proceso',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('Proceso X')),
                  DataColumn(label: Text('Proceso Y')),
                  DataColumn(label: Text('Producción (Kg)')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Responsable')),
                ],
                rows: [
                  DataRow(cells: [
                    DataCell(Text(formatoFecha.format(fecha))),
                    DataCell(Text(ultimoProceso!['proceso_x'].toString())),
                    DataCell(Text(ultimoProceso!['proceso_y'].toString())),
                    DataCell(Text(produccionKg != null
                        ? produccionKg.toStringAsFixed(2)
                        : 'N/A')),
                    DataCell(
                      Text(
                        ultimoProceso!['estado'],
                        style: TextStyle(
                          color: ultimoProceso!['estado'] == 'En progreso'
                              ? Colors.orange.shade700
                              : Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(Text(ultimoProceso!['nombre_persona'])),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorialTable() {
    if (historialProcesos.isEmpty) {
      return const Card(
          child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('No hay historial de procesos.')),
      ));
    }

    final formatoFecha = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Historial de Procesos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('Proceso X')),
                  DataColumn(label: Text('Proceso Y')),
                  DataColumn(label: Text('Producción (Kg)')),
                  DataColumn(label: Text('Responsable')),
                ],
                rows: historialProcesos.map((proceso) {
                  final fecha = DateTime.parse(proceso['fecha']);
                  // --- CAMBIO: Usamos los nuevos nombres de campos ---
                  final produccionKg = proceso['produccion_kg_resumen'];
                  return DataRow(cells: [
                    DataCell(Text(formatoFecha.format(fecha))),
                    DataCell(Text(proceso['proceso_x'].toString())),
                    DataCell(Text(proceso['proceso_y'].toString())),
                    DataCell(Text(produccionKg != null
                        ? produccionKg.toStringAsFixed(2)
                        : 'N/A')),
                    DataCell(Text(proceso['nombre_persona'])),
                  ]);
                }).toList(),
              ),
            ),
            // (La lógica de paginación no cambia)
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Procesos de Nata'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      drawer: AppDrawer(items: drawerItems, currentRoute: '/procesos'),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProcesoCard('Proceso X', procesosX, selectedProcesoX,
                      (value) => setState(() => selectedProcesoX = value)),
                  const SizedBox(height: 16),
                  _buildProcesoCard('Proceso Y', procesosY, selectedProcesoY,
                      (value) => setState(() => selectedProcesoY = value)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              procesosCongelados ? null : _iniciarProceso,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Iniciar Proceso'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: procesosCongelados
                              ? _mostrarDialogoFinalizarProceso
                              : null,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Finalizar Proceso'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildUltimoProcesoCard(),
                  const SizedBox(height: 24),
                  _buildHistorialTable(),
                ],
              ),
            ),
    );
  }
}
// REEMPLAZA TU CÓDIGO CON TODO ESTE BLOQUE

class EntregaControllers {
  final TextEditingController cantidad = TextEditingController();
  final TextEditingController destinatario = TextEditingController();

  // Método para liberar la memoria de los controladores de esta entrega.
  void dispose() {
    cantidad.dispose();
    destinatario.dispose();
  }
}

// --- El Widget Principal del Diálogo, ahora más inteligente ---

class _FinalizarProcesoDialog extends StatefulWidget {
  final List<TipoEnvase> tiposDeEnvase;
  final Map<String, dynamic> procesoAFinalizar;

  const _FinalizarProcesoDialog({
    Key? key,
    required this.tiposDeEnvase,
    required this.procesoAFinalizar,
  }) : super(key: key);

  @override
  State<_FinalizarProcesoDialog> createState() =>
      _FinalizarProcesoDialogState();
}

class _FinalizarProcesoDialogState extends State<_FinalizarProcesoDialog> {
  // --- Propiedades del Estado ---
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numeroLoteController;
  late TextEditingController _lecheSobranteController;

  // CAMBIO 1: El estado principal ahora es un mapa que asocia el ID de un envase
  // con una LISTA de controladores para sus múltiples entregas.
  late Map<int, List<EntregaControllers>> _entregasPorEnvase;

  bool _mostrarCampoLecheSobrante = false;

  // --- Ciclo de Vida del Widget ---

  @override
  void initState() {
    super.initState();

    // Inicialización de los controladores globales del lote.
    _numeroLoteController = TextEditingController();
    _lecheSobranteController = TextEditingController();

    // CAMBIO 2: Inicializamos la nueva estructura de estado.
    // Cada tipo de envase comienza con una sola fila de entrega vacía.
    _entregasPorEnvase = {
      for (var envase in widget.tiposDeEnvase)
        envase.idTipoEnvase: [EntregaControllers()]
    };

    // La lógica para la leche sobrante permanece igual.
    final procesoX = widget.procesoAFinalizar['proceso_x'] as int;
    final procesoY = widget.procesoAFinalizar['proceso_y'] as int?;

    if (procesoX == 6 || procesoY == 6) {
      _mostrarCampoLecheSobrante = true;
    }
  }

  @override
  void dispose() {
    // Liberar la memoria de los controladores globales.
    _numeroLoteController.dispose();
    _lecheSobranteController.dispose();

    // CAMBIO 3: Es crucial iterar y liberar la memoria de CADA controlador anidado.
    _entregasPorEnvase.forEach((_, listaDeEntregas) {
      for (var entrega in listaDeEntregas) {
        entrega.dispose();
      }
    });
    super.dispose();
  }

  // --- Métodos de Lógica ---

  void _onAceptar() {
    if (_formKey.currentState?.validate() ?? false) {
      final detalles = <DetalleProduccion>[];

      // CAMBIO 4: La lógica para recolectar los datos ahora itera sobre la nueva estructura.
      _entregasPorEnvase.forEach((idEnvase, listaDeEntregas) {
        for (var entregaController in listaDeEntregas) {
          final cantidadStr = entregaController.cantidad.text;
          final destinatarioStr = entregaController.destinatario.text;

          // Solo procesamos las filas que tienen datos.
          if (cantidadStr.isNotEmpty && destinatarioStr.isNotEmpty) {
            final cantidad = int.tryParse(cantidadStr);
            if (cantidad != null && cantidad > 0) {
              detalles.add(DetalleProduccion(
                idTipoEnvase: idEnvase,
                cantidad: cantidad,
                destinatario: destinatarioStr,
              ));
            }
          }
        }
      });

      if (detalles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Debe ingresar al menos una entrega con cantidad y destinatario.'),
          backgroundColor: Colors.red,
        ));
        return;
      }

      // CAMBIO 5: Se construye el nuevo payload sin el destinatario global.
      final payload = FinalizacionPayload(
        numeroLote: _numeroLoteController.text,
        lecheSobrante: _lecheSobranteController.text.isNotEmpty
            ? double.tryParse(_lecheSobranteController.text)
            : null,
        detallesProduccion: detalles,
      );

      Navigator.of(context).pop(payload);
    }
  }

  // --- Construcción de la Interfaz de Usuario ---
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Aumentamos el padding para dar más espacio a los lados.
      insetPadding:
          const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      title: const Text('Finalizar y Registrar Producción'),
      content: Form(
        key: _formKey,
        // --- CORRECCIÓN AQUÍ ---
        // Se envuelve el contenido en un SizedBox para controlar el ancho del diálogo.
        child: SizedBox(
          width: MediaQuery.of(context).size.width *
              0.9, // Usa el 90% del ancho de la pantalla.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _numeroLoteController,
                  decoration: const InputDecoration(
                      labelText: 'Número de Lote *',
                      border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                ),
                if (_mostrarCampoLecheSobrante)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: TextFormField(
                      controller: _lecheSobranteController,
                      decoration: const InputDecoration(
                          labelText: 'Leche Sobrante/Desechada (L)',
                          suffixText: 'L',
                          border: OutlineInputBorder()),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'))
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const Text('Producción Detallada por Entrega',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Divider(),
                ...widget.tiposDeEnvase.map((envase) {
                  final entregas = _entregasPorEnvase[envase.idTipoEnvase]!;
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(envase.nombre,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          ...List.generate(entregas.length, (index) {
                            final entrega = entregas[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: entrega.cantidad,
                                      decoration: const InputDecoration(
                                          labelText: 'Cantidad',
                                          border: OutlineInputBorder()),
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      validator: (value) {
                                        // Validación opcional por fila
                                        if (entrega
                                                .destinatario.text.isNotEmpty &&
                                            (value == null || value.isEmpty)) {
                                          return 'Req.';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: TextFormField(
                                      controller: entrega.destinatario,
                                      decoration: const InputDecoration(
                                          labelText: 'Destinatario',
                                          border: OutlineInputBorder()),
                                      validator: (value) {
                                        if (entrega.cantidad.text.isNotEmpty &&
                                            (value == null || value.isEmpty)) {
                                          return 'Requerido';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                        Icons.remove_circle_outline,
                                        color: Colors.redAccent),
                                    onPressed: () {
                                      setState(() {
                                        if (entregas.length > 1) {
                                          entrega.dispose();
                                          entregas.removeAt(index);
                                        }
                                      });
                                    },
                                  )
                                ],
                              ),
                            );
                          }),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Añadir Destinatario'),
                              onPressed: () {
                                setState(() {
                                  entregas.add(EntregaControllers());
                                });
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar')),
        ElevatedButton(onPressed: _onAceptar, child: const Text('Finalizar')),
      ],
    );
  }
}
