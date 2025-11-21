import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/auth_service.dart';
import 'login_screen.dart';
import 'guide_requests_screen.dart';
import 'guide_profile_screen.dart';

class GuideHome extends StatefulWidget {
  const GuideHome({super.key});

  @override
  State<GuideHome> createState() => _GuideHomeState();
}

class _GuideHomeState extends State<GuideHome> {
  int _idx = 0;
  int? _guideId;

  final _titles = const [
    "Solicitudes (Guía)",
    "Mi Perfil",
  ];

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  Future<void> _loadMe() async {
    final me = await ApiService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _guideId = me?['id'] as int?;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.background;

    final pages = <Widget>[
      // embebido = true para no duplicar AppBar
      GuideRequestsScreen(embedded: true),
      GuideProfileScreen(guideId: _guideId, embedded: true),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
      body: SafeArea(
        child: Material(
          color: bg,
          child: pages[_idx],
        ),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: _GuideBottomBar(),
      ),
    );
  }
}

class _GuideBottomBar extends StatefulWidget {
  const _GuideBottomBar();

  @override
  State<_GuideBottomBar> createState() => _GuideBottomBarState();
}

class _GuideBottomBarState extends State<_GuideBottomBar> {
  @override
  Widget build(BuildContext context) {
    // Usamos un InheritedWidget simple via ModalRoute para comunicar índice
    final state = context.findAncestorStateOfType<_GuideHomeState>();
    final idx = state?._idx ?? 0;

    return NavigationBar(
      selectedIndex: idx,
      onDestinationSelected: (i) => state?.setState(() => state._idx = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment),
          label: "Solicitudes",
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: "Mi Perfil",
        ),
      ],
    );
  }
}
