import 'package:flutter/material.dart';
import '../api/api_service.dart';

class GuideProfileScreen extends StatefulWidget {
  final int? guideId;
  final bool embedded;
  const GuideProfileScreen({super.key, this.guideId, this.embedded = false});

  @override
  State<GuideProfileScreen> createState() => _GuideProfileScreenState();
}

class _GuideProfileScreenState extends State<GuideProfileScreen> {
  Map<String, dynamic>? profile;
  bool loading = true;
  int? _gid;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    int? gid = widget.guideId;
    if (gid == null) {
      final me = await ApiService.getCurrentUser();
      gid = me?['id'] as int?;
    }
    if (gid == null) {
      setState(() { loading = false; });
      return;
    }
    final data = await ApiService.fetchGuideProfile(gid);
    if (!mounted) return;
    setState(() {
      _gid = gid;
      profile = data;
      loading = false;
    });
  }

  Widget _buildBody() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (profile == null) return const Center(child: Text("Perfil no disponible"));
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(profile!['full_name']?.toString().isNotEmpty == true
                  ? profile!['full_name']
                  : profile!['username'] ?? "Guía",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.star),
            const SizedBox(width: 6),
            Text("${(profile!['rating_avg'] as num).toStringAsFixed(1)} / 5"),
            const SizedBox(width: 12),
            Text("(${profile!['rating_count']} calificaciones)"),
          ]),
          if (_gid != null) Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text("ID Guía: $_gid", style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return _buildBody();
    }
    return Scaffold(
      appBar: AppBar(title: const Text("Perfil del Guía")),
      body: _buildBody(),
    );
  }
}
