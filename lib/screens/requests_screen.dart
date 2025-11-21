import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'add_request_screen.dart';
import 'request_detail_screen.dart';

class RequestsScreen extends StatefulWidget {
  @override
  _RequestsScreenState createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  List<dynamic> requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final data = await ApiService.fetchRequests();
      setState(() {
        requests = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar solicitudes")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Mis Solicitudes")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? Center(child: Text("No tienes solicitudes"))
              : ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, i) {
                    final r = requests[i];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        title: Text("${r['service_type']}"),
                        subtitle: Text("Origen: ${r['origin_text']}\nDestino: ${r['dest_text']}"),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'view') {
                              final res = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => RequestDetailScreen(requestId: r['id'])),
                              );
                              if (res == 'deleted') _loadRequests();
                            } else if (value == 'delete') {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text("Confirmar"),
                                  content: Text("Eliminar solicitud #${r['id']}?"),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancelar")),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Eliminar")),
                                  ],
                                ),
                              );
                              if (ok == true) {
                                final success = await ApiService.deleteRequest(r['id']);
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Solicitud eliminada")));
                                  _loadRequests();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al eliminar")));
                                }
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'view', child: Text('Ver')),
                            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddRequestScreen()),
          );
          if (added == true) _loadRequests();
        },
      ),
    );
  }
}
