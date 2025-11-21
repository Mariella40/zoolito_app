import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api/api_service.dart';

class EditPetScreen extends StatefulWidget {
  final int petId;
  EditPetScreen({required this.petId});

  @override
  _EditPetScreenState createState() => _EditPetScreenState();
}

class _EditPetScreenState extends State<EditPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _speciesController = TextEditingController();
  final _breedController = TextEditingController();
  final _notesController = TextEditingController();
  bool loading = true;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    _loadPet();
  }

  Future<void> _loadPet() async {
    final data = await ApiService.getPetDetail(widget.petId);
    if (data != null) {
      _nameController.text = data['name'] ?? '';
      _speciesController.text = data['species'] ?? '';
      _breedController.text = data['breed'] ?? '';
      _notesController.text = data['notes'] ?? '';
    }
    setState(() => loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => submitting = true);
    final success = await ApiService.updatePet(widget.petId, {
      "name": _nameController.text,
      "species": _speciesController.text,
      "breed": _breedController.text,
      "notes": _notesController.text,
    });
    setState(() => submitting = false);
    if (success) {
      Navigator.pop(context, 'updated');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al actualizar mascota")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Editar Mascota")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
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
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: submitting ? null : _save,
                      child: submitting
                          ? CircularProgressIndicator()
                          : Text("Guardar cambios"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
