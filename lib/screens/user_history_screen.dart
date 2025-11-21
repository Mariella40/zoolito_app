// lib/screens/user_history_screen.dart
import 'package:flutter/material.dart';
import '../api/api_service.dart';

class UserHistoryScreen extends StatefulWidget {
  @override
  State<UserHistoryScreen> createState() => _UserHistoryScreenState();
}

class _UserHistoryScreenState extends State<UserHistoryScreen> {
  List<dynamic> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await ApiService.fetchUserHistoryRequests();
    setState(() { items = data; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Historial de Servicios")),
      body: loading ? Center(child: CircularProgressIndicator())
      : items.isEmpty ? Center(child: Text("No hay servicios"))
      : ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final r = items[i] as Map<String, dynamic>;
            final rating = r['rating'];
            return Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                title: Text("${r['service_type']}  #${r['id']}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Origen: ${r['origin_text']}"),
                    Text("Destino: ${r['dest_text']}"),
                    const SizedBox(height: 6),
                    if (rating != null)
                      Row(children: [
                        Icon(Icons.star),
                        const SizedBox(width: 4),
                        Text("${rating['stars']}"),
                        const SizedBox(width: 8),
                        Expanded(child: Text(rating['comment'] ?? "")),
                      ])
                    else
                      Text("Sin calificación"),
                  ],
                ),
              ),
            );
          },
        ),
    );
  }
}
