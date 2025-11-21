// lib/screens/pet_detail_screen.dart
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'edit_pet_screen.dart';

class PetDetailScreen extends StatefulWidget {
  final int petId;
  PetDetailScreen({required this.petId});

  @override
  _PetDetailScreenState createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  Map<String, dynamic>? pet;
  bool loading = true;
  bool deleting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await ApiService.getPetDetail(widget.petId);
    setState(() {
      pet = data;
      loading = false;
    });
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Confirmar"),
        content: Text("Eliminar ${pet?['name']}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancelar")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Eliminar")),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => deleting = true);
    final success = await ApiService.deletePet(widget.petId);
    setState(() => deleting = false);
    if (success) {
      Navigator.pop(context, 'deleted'); // informar a la lista que borró
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al eliminar")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detalle Mascota"),
        actions: [
          IconButton(icon: Icon(Icons.delete), onPressed: pet == null || deleting ? null : _delete),
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditPetScreen(petId: widget.petId)));
              if (res == 'updated') _load(); // recargar detalle
            },
          ),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pet?['name'] ?? '', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Especie: ${pet?['species'] ?? ''}"),
                  Text("Raza: ${pet?['breed'] ?? ''}"),
                  SizedBox(height: 12),
                  Text("Observaciones:"),
                  Text(pet?['notes'] ?? ""),
                ],
              ),
            ),
    );
  }
}
