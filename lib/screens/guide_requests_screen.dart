import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/auth_service.dart';
import 'login_screen.dart';

const MILESTONES = [
  {"key": "arrival_origin", "label": "Llegada al Origen"},
  {"key": "pet_on_board", "label": "Mascota a Bordo"},
  {"key": "delivered", "label": "Entrega Exitosa en Destino"},
];

class GuideRequestsScreen extends StatefulWidget {
  final bool embedded; // ⬅️ NUEVO
  const GuideRequestsScreen({super.key, this.embedded = false});

  @override
  _GuideRequestsScreenState createState() => _GuideRequestsScreenState();
}

class _GuideRequestsScreenState extends State<GuideRequestsScreen> with SingleTickerProviderStateMixin {
  List<dynamic> available = [];
  List<dynamic> assigned = [];
  bool loadingAvailable = true;
  bool loadingAssigned = true;
  bool performingAction = false;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadAvailable(), _loadAssigned()]);
  }

  Future<void> _loadAvailable() async {
    setState(() => loadingAvailable = true);
    final a = await ApiService.fetchGuideAvailableRequests();
    setState(() {
      available = a;
      loadingAvailable = false;
    });
  }

  Future<void> _loadAssigned() async {
    setState(() => loadingAssigned = true);
    final a = await ApiService.fetchGuideAssignedRequests();
    setState(() {
      assigned = a;
      loadingAssigned = false;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  List<String> _registeredKeys(Map<String, dynamic> req) {
    if (req.containsKey('milestones') && req['milestones'] is List) {
      final list = req['milestones'] as List;
      try {
        return List<String>.from(list.map((m) => m['milestone']));
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<void> _acceptRequest(int requestId) async {
    setState(() => performingAction = true);
    final ok = await ApiService.acceptRequest(requestId);
    setState(() => performingAction = false);
    if (ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Solicitud tomada correctamente")));
      await _loadAll();
      _tabController.animateTo(1);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al tomar la solicitud")));
    }
  }

  Future<void> _recordMilestone(int reqId, String milestoneKey) async {
    setState(() => performingAction = true);
    final res = await ApiService.createMilestone(reqId, milestoneKey);
    setState(() => performingAction = false);
    if (res != null && res.containsKey('id')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hito registrado")));
      await _loadAssigned();
    } else {
      if (!mounted) return;
      String msg = "Error al registrar hito";
      if (res != null && res.containsKey('error')) msg = res['error'].toString();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _confirmAccept(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirmar toma"),
        content: Text("¿Deseas tomar la solicitud #$id y asignarla a ti?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Tomar")),
        ],
      ),
    );
    if (ok == true) _acceptRequest(id);
  }

  Widget _buildAvailableList() {
    if (loadingAvailable) return const Center(child: CircularProgressIndicator());
    if (available.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text("No hay solicitudes disponibles")));
    }
    return RefreshIndicator(
      onRefresh: _loadAvailable,
      child: ListView.builder(
        itemCount: available.length,
        itemBuilder: (context, i) {
          final r = available[i] as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(
                  children: [
                    Expanded(child: Text("ID: ${r['id']} - ${r['service_type']}", style: const TextStyle(fontWeight: FontWeight.bold))),
                    ElevatedButton(
                      onPressed: performingAction ? null : () => _confirmAccept(r['id']),
                      child: const Text("Tomar"),
                    )
                  ],
                ),
                const SizedBox(height: 6),
                Text("Origen: ${r['origin_text']}"),
                Text("Destino: ${r['dest_text']}"),
                if ((r['pet_detail'] != null && r['pet_detail']['name'] != null) || (r['quick_pet_name'] ?? "").toString().isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text("Mascota: ${r['pet_detail']?['name'] ?? r['quick_pet_name']}")),
                if ((r['observations'] ?? '').toString().isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text("Obs: ${r['observations']}")),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAssignedList() {
    if (loadingAssigned) return const Center(child: CircularProgressIndicator());
    if (assigned.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text("No tienes solicitudes asignadas")));
    }
    return RefreshIndicator(
      onRefresh: _loadAssigned,
      child: ListView.builder(
        itemCount: assigned.length,
        itemBuilder: (context, i) {
          final r = assigned[i] as Map<String, dynamic>;
          final regs = _registeredKeys(r);
          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("ID: ${r['id']}  - ${r['service_type']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text("Origen: ${r['origin_text']}"),
                Text("Destino: ${r['dest_text']}"),
                if ((r['pet_detail'] != null && r['pet_detail']['name'] != null) || (r['quick_pet_name'] ?? "").toString().isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text("Mascota: ${r['pet_detail']?['name'] ?? r['quick_pet_name']}")),
                if ((r['observations'] ?? '').toString().isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text("Obs: ${r['observations']}")),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: MILESTONES.map((m) {
                    final idx = MILESTONES.indexOf(m);
                    final prevOk = idx == 0 ? true : regs.contains(MILESTONES[idx - 1]['key']);
                    final already = regs.contains(m['key']);
                    return ElevatedButton(
                      onPressed: (!prevOk || already || performingAction) ? null : () => _recordMilestone(r['id'], m['key']!),
                      child: Text(already ? "${m['label']!} ✓" : m['label']!),
                    );
                  }).toList(),
                )
              ]),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Si es embebido, pintamos solo el contenido (TabBar y cuerpo)
    final content = Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Disponibles"),
            Tab(text: "Mis solicitudes"),
          ],
          labelColor: Theme.of(context).colorScheme.primary,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              Padding(padding: const EdgeInsets.only(top: 8), child: _buildAvailableList()),
              Padding(padding: const EdgeInsets.only(top: 8), child: _buildAssignedList()),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return content;
    }

    // Modo standalone (si la abres directamente)
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel Guía - Zoolito"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: "Refrescar", onPressed: _loadAll),
          IconButton(icon: const Icon(Icons.logout), tooltip: "Cerrar sesión", onPressed: _logout),
        ],
      ),
      body: SafeArea(child: content),
    );
  }
}
