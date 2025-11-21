import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api/api_service.dart';

class AddPetScreen extends StatefulWidget {
  @override
  _AddPetScreenState createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _speciesController = TextEditingController();
  final _breedController = TextEditingController();
  final _notesController = TextEditingController();

  bool loading = false;

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);
    final success = await ApiService.addPet({
      "name": _nameController.text,
      "species": _speciesController.text,
      "breed": _breedController.text,
      "notes": _notesController.text,
    });

    setState(() => loading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al guardar la mascota")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Agregar Mascota")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Nombre"),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Campo obligatorio";
                  if (!RegExp(r"^[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(v)) {
                    return "Solo letras, números y espacios";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _speciesController,
                decoration: InputDecoration(labelText: "Especie"),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]"),
                  ),
                ],
              ),
              TextFormField(
                controller: _breedController,
                decoration: InputDecoration(labelText: "Raza"),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]"),
                  ),
                ],
              ),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(labelText: "Observaciones"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : _savePet,
                child: loading
                    ? CircularProgressIndicator()
                    : Text("Guardar Mascota"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
