// lib/screens/request_detail_screen.dart
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'package:intl/intl.dart';
import 'edit_request_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  final int requestId;
  RequestDetailScreen({required this.requestId});

  @override
  _RequestDetailScreenState createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  Map<String, dynamic>? req;
  bool loading = true;
  bool deleting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await ApiService.getRequestDetail(widget.requestId);
    setState(() {
      req = data;
      loading = false;
    });
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Confirmar"),
        content: Text("Eliminar solicitud #${widget.requestId}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancelar")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Eliminar")),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => deleting = true);
    final success = await ApiService.deleteRequest(widget.requestId);
    setState(() => deleting = false);
    if (success) {
      Navigator.pop(context, 'deleted');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al eliminar")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat.yMd().add_jm();
    return Scaffold(
      appBar: AppBar(
        title: Text("Detalle Solicitud"),
        actions: [
          IconButton(icon: Icon(Icons.delete), onPressed: req == null || deleting ? null : _delete),
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditRequestScreen(requestId: widget.requestId)));
              if (res == 'updated') _load(); // recargar detalle
            },
          ),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Tipo: ${req?['service_type']}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                if (req?['scheduled_datetime'] != null)
                  Text("Programada: ${df.format(DateTime.parse(req!['scheduled_datetime']).toLocal())}"),
                SizedBox(height: 8),
                Text("Origen: ${req?['origin_text']}"),
                if (req?['origin_lat'] != null) Text("Lat/Lng origen: ${req?['origin_lat']}, ${req?['origin_lng']}"),
                SizedBox(height: 8),
                Text("Destino: ${req?['dest_text']}"),
                if (req?['dest_lat'] != null) Text("Lat/Lng destino: ${req?['dest_lat']}, ${req?['dest_lng']}"),
                SizedBox(height: 8),
                Text("Mascota: ${req?['pet_detail'] != null ? req!['pet_detail']['name'] : (req?['quick_pet_name'] ?? 'N/A')}"),
                SizedBox(height: 8),
                Text("Observaciones: ${req?['observations'] ?? ''}"),
                SizedBox(height: 12),
                Text("Creada: ${df.format(DateTime.parse(req!['created_at']).toLocal())}"),
              ]),
            ),
    );
  }
}
