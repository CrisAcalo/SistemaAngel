// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'CREMOR';

  @override
  String get login => 'Iniciar Sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get settings => 'Configuración';

  @override
  String get profile => 'Mi Perfil';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get currentPassword => 'Contraseña Actual';

  @override
  String get newPassword => 'Nueva Contraseña';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get passwordsDontMatch => 'Las contraseñas no coinciden';

  @override
  String get identification => 'Número de Cédula';

  @override
  String get firstName => 'Nombres';

  @override
  String get lastName => 'Apellidos';

  @override
  String get phone => 'Teléfono';

  @override
  String get address => 'Dirección';

  @override
  String get birthDate => 'Fecha de Nacimiento';

  @override
  String get children => 'Número de Hijos';

  @override
  String get civilStatus => 'Estado Civil';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get lightMode => 'Modo Claro';

  @override
  String get changeLanguage => 'Cambiar Idioma';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get bloodType => 'Tipo de Sangre';

  @override
  String get availability => 'Disponibilidad';

  @override
  String get drivingLicense => 'Tipo de Licencia';

  @override
  String get licenseExpiration => 'Vencimiento de Licencia';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get success => 'Éxito';

  @override
  String get error => 'Error';

  @override
  String get profileUpdated => 'Perfil actualizado correctamente';

  @override
  String get unknownError => 'Error desconocido';

  @override
  String get connectionError => 'Error de conexión';

  @override
  String get loading => 'Cargando...';

  @override
  String get required => 'Este campo es requerido';

  @override
  String get invalidEmail => 'Correo electrónico inválido';

  @override
  String get invalidPhone => 'Teléfono inválido';

  @override
  String get invalidDate => 'Fecha inválida';

  @override
  String get invalidNumber => 'Número inválido';

  @override
  String get systemTheme => 'Tema del Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get theme => 'Tema';

  @override
  String get changePassword => 'Cambiar Contraseña';

  @override
  String get incorrectPassword => 'Contraseña actual incorrecta';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get confirmLogout => '¿Estás seguro que deseas cerrar sesión?';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get dashboard => 'Panel Principal';

  @override
  String get vehicles => 'Vehículos';

  @override
  String get assignments => 'Asignaciones';

  @override
  String get milk => 'Leche';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get supervisorPanel => 'Panel de Supervisor';

  @override
  String get creamManager => 'Panel Jefe de Nata';

  @override
  String get iceCreamManager => 'Panel Jefe de Helados';

  @override
  String get creamWorker => 'Panel Trabajador de Nata';

  @override
  String get iceCreamWorker => 'Panel Trabajador de Helados';

  @override
  String get companyName => 'INPSEG';
}
