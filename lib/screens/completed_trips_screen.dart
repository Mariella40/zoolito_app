import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'rating_screen.dart';

class CompletedTripsScreen extends StatefulWidget {
  const CompletedTripsScreen({super.key});
  @override
  State<CompletedTripsScreen> createState() => _CompletedTripsScreenState();
}

class _CompletedTripsScreenState extends State<CompletedTripsScreen> {
  bool loading = true;
  List<dynamic> items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _isDelivered(Map<String, dynamic> r) {
    if (r['confirmed'] == true) return true;
    if (r['milestones'] is List) {
      final ms = r['milestones'] as List;
      try {
        // esperamos objetos: [{milestone: 'delivered', ...}]
        return ms.any((m) => (m is Map) && m['milestone'] == 'delivered');
      } catch (_) {}
    }
    return false;
  }

  Future<void> _load() async {
    final all = await ApiService.fetchUserHistoryRequests(); // trae todas
    final completed = all.where((r) => _isDelivered(r as Map<String, dynamic>)).toList();
    setState(() {
      items = completed;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) return const Center(child: Text("No tienes viajes finalizados"));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, i) {
          final r = items[i] as Map<String, dynamic>;
          final rating = r['rating']; // puede ser null
          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Solicitud #${r['id']} - ${r['service_type']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text("Origen: ${r['origin_text']}"),
                Text("Destino: ${r['dest_text']}"),
                const SizedBox(height: 8),
                if (rating != null)
                  Row(children: [
                    const Icon(Icons.star),
                    const SizedBox(width: 4),
                    Text("${rating['stars']}"),
                    const SizedBox(width: 8),
                    Expanded(child: Text(rating['comment'] ?? "")),
                  ])
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.rate_review),
                      label: const Text("Calificar"),
                      onPressed: () async {
                        final ok = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RatingScreen(
                              requestId: r['id'] as int,
                              title: "Calificar solicitud #${r['id']}",
                            ),
                          ),
                        );
                        if (ok == true) _load();
                      },
                    ),
                  )
              ]),
            ),
          );
        },
      ),
    );
  }
}
