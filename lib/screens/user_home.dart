import 'package:flutter/material.dart';
import '../api/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/pets_screen.dart';
import '../screens/requests_screen.dart';
import '../screens/completed_trips_screen.dart';
import '../screens/user_history_screen.dart';

class UserHome extends StatefulWidget {
  const UserHome({super.key});
  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  int _idx = 0;

  final _titles = const [
    "Mis Mascotas",
    "Solicitar Servicios",
    "Viajes Finalizados",
    "Historial",
  ];

  final _pages = <Widget>[
    PetsScreen(),
    RequestsScreen(),
    CompletedTripsScreen(),
    UserHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(_titles[_idx]),
        actions: [
          IconButton(
            tooltip: "Cerrar sesión",
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child: SafeArea(
          child: Material(
            color: bg,
            child: _pages[_idx],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea( // ⬅️ asegura visibilidad
        top: false,
        child: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: (i) => setState(() => _idx = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.pets_outlined), selectedIcon: Icon(Icons.pets), label: "Mascotas"),
            NavigationDestination(icon: Icon(Icons.directions_car_outlined), selectedIcon: Icon(Icons.directions_car), label: "Servicios"),
            NavigationDestination(icon: Icon(Icons.star_border), selectedIcon: Icon(Icons.star), label: "Calificar"),
            NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history), label: "Historial"),
          ],
        ),
      ),
    );
  }
}
