import 'package:flutter/material.dart';
import 'package:cremorapp/generated/l10n/app_localizations.dart';
import '../controllers/current_user_controller.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_bar_with_settings.dart';
import '../widgets/custom_fab.dart';
import '../utils/ui_helpers.dart' hide AppIcons;
import '../utils/icons.dart';
import '../utils/drawer_items_helper.dart';
import 'registro_entrada_nata_screen.dart';
import 'registro_salida_nata_screen.dart';

class TrabajadorNataView extends StatelessWidget {
  const TrabajadorNataView({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = CurrentUserController.currentUser;
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return const SizedBox.shrink();
    }

    final baseItems = [
      DrawerItem(
        titleKey: 'dashboard',
        icon: AppIcons.home,
        route: '/trabajador-nata',
      ),
      DrawerItem(
        titleKey: 'bodega', 
        icon: Icons.inventory_2,
        route: '/vista-bodega',
      ),
      
      // --- NUEVO: Item para Producción de Helados ---
      DrawerItem(
        titleKey: 'produccionHelados', // Deberás añadir esta clave a tus archivos de localización
        icon: Icons.ac_unit, // Ícono para helados
        route: '/produccion-helados', // La ruta que definimos en main.dart
      ),
      // --- FIN NUEVO ---

      DrawerItem(
        titleKey: 'horasExtras',
        icon: Icons.timer_outlined,
        route: '/horas-extras',
      ),
      DrawerItem(
        titleKey: 'reemplazo',
        icon: Icons.switch_account_outlined,
        route: '/reemplazo',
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
        title: 'Panel Trabajador de Nata',
        titleKey: 'trabajador_nata',
        elevation: 4,
      ),
      drawer: AppDrawer(currentRoute: '/trabajador-nata', items: drawerItems),
      floatingActionButton: SpeedDialFAB(
        backgroundColor: theme.colorScheme.primary,
        mainIcon: Icons.add,
        tooltip: t.settings,
        actions: [
          SpeedDialItem(
            icon: Icons.login,
            label: 'Registrar Entrada',
            backgroundColor: Colors.green,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RegistroEntradaNataScreen(
                    idPersona: currentUser.idPersona,
                    nombres: currentUser.nombres,
                    apellidos: currentUser.apellidos,
                    rol: 'Trabajador de Nata',
                    idRol: currentUser.idRol,
                  ),
                ),
              );
            },
          ),
          SpeedDialItem(
            icon: Icons.logout,
            label: 'Registrar Salida',
            backgroundColor: Colors.red,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RegistroSalidaNataScreen(
                    idPersona: currentUser.idPersona,
                    nombres: currentUser.nombres,
                    apellidos: currentUser.apellidos,
                    rol: 'Trabajador de Nata',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenido, ${currentUser.nombres}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            UIHelpers.vSpaceMedium,
            Text(
              'Panel de Control',
              style: TextStyle(
                fontSize: 16,
                color: theme.colorScheme.secondary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(Icons.inventory_2, color: theme.primaryColor),
                title: const Text('Acceder a la Bodega'),
                subtitle: const Text('Ver stock de productos y materiales'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).pushNamed('/vista-bodega');
                },
              ),
            ),
            
            // --- NUEVO: Tarjeta de acceso rápido para Producción de Helados ---
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(Icons.ac_unit, color: theme.primaryColor),
                title: const Text('Producción de Helados'),
                subtitle: const Text('Iniciar y gestionar el proceso de 3 fases'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).pushNamed('/produccion-helados');
                },
              ),
            ),
            // --- FIN NUEVO ---

            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(Icons.timer_outlined, color: theme.primaryColor),
                title: const Text('Solicitar Horas Extras'),
                subtitle: const Text('Registra tiempo adicional trabajado'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).pushNamed('/horas-extras');
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(Icons.switch_account_outlined, color: theme.primaryColor),
                title: const Text('Solicitar Reemplazo'),
                subtitle: const Text('Pide un trabajador para cubrir tu turno'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).pushNamed('/reemplazo');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}