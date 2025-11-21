import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'add_pet_screen.dart';
import 'pet_detail_screen.dart';

class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});
  @override
  PetsScreenState createState() => PetsScreenState();
}

class PetsScreenState extends State<PetsScreen> {
  List<dynamic> pets = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    try {
      final data = await ApiService.fetchPets();
      if (!mounted) return;
      setState(() {
        pets = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al cargar mascotas")),
      );
    }
  }

  Future<void> _goAddPet() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPetScreen()),
    );
    if (added == true) {
      _loadPets();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.background;

    Widget content;
    if (loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (pets.isEmpty) {
      // Scrollable para que funcione el RefreshIndicator
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 100),
          const Center(child: Text("No tienes mascotas registradas")),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Agregar mascota"),
              onPressed: _goAddPet,
            ),
          ),
        ],
      );
    } else {
      content = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: pets.length,
        itemBuilder: (context, index) {
          final pet = pets[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(pet['name'] ?? ''),
              subtitle: Text("${pet['species'] ?? ''} - ${pet['breed'] ?? ''}"),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'view') {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PetDetailScreen(petId: pet['id'] as int)),
                    );
                    if (res == 'deleted') _loadPets();
                  } else if (value == 'delete') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Confirmar"),
                        content: Text("¿Eliminar ${pet['name']}?"),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Eliminar")),
                        ],
                      ),
                    );
                    if (ok == true) {
                      final success = await ApiService.deletePet(pet['id'] as int);
                      if (!mounted) return;
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mascota eliminada")));
                        _loadPets();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al eliminar")));
                      }
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'view', child: Text('Ver')),
                  PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
              ),
            ),
          );
        },
      );
    }

    // Fondo + pull-to-refresh + FAB interno para no depender del Scaffold de arriba
    return Stack(
      children: [
        Material(
          color: bg,
          child: RefreshIndicator(
            onRefresh: _loadPets,
            child: content,
          ),
        ),

        // FAB flotante en esquina inferior derecha
        Positioned(
          right: 16,
          bottom: 16 + MediaQuery.of(context).padding.bottom, // evita solaparse con la NavigationBar
          child: FloatingActionButton(
            onPressed: _goAddPet,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
