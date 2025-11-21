import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'package:flutter/services.dart';

class AddRequestScreen extends StatefulWidget {
  @override
  _AddRequestScreenState createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends State<AddRequestScreen> {
  List<dynamic> pets = [];
  bool loading = true;
  bool submitting = false;

  // Form fields
  String serviceType = "traslado"; // default
  String scheduleType = "immediate"; // default
  DateTime? scheduledDateTime;
  final originController = TextEditingController();
  final destController = TextEditingController();
  double? originLat;
  double? originLng;
  double? destLat;
  double? destLng;
  int? selectedPetId;
  bool useQuickPet = false;
  final quickPetNameController = TextEditingController();
  final quickPetSpeciesController = TextEditingController();
  final quickPetNotesController = TextEditingController();
  final observationsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    try {
      final data = await ApiService.fetchPets();
      setState(() {
        pets = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al cargar mascotas")));
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(minutes: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: DateTime.now().hour, minute: 0),
    );
    if (time == null) return;
    setState(() {
      scheduledDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (originController.text.trim().isEmpty ||
        destController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Origen y destino son requeridos")),
      );
      return;
    }
    if (scheduleType == "scheduled" && scheduledDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Selecciona fecha y hora programada")),
      );
      return;
    }

    setState(() => submitting = true);

    final success = await ApiService.addRequest(
      serviceType: serviceType,
      scheduleType: scheduleType,
      scheduledDatetime: scheduledDateTime,
      originText: originController.text.trim(),
      originLat: originLat,
      originLng: originLng,
      destText: destController.text.trim(),
      destLat: destLat,
      destLng: destLng,
      petId: useQuickPet ? null : selectedPetId,
      quickPetName: useQuickPet ? quickPetNameController.text.trim() : null,
      quickPetSpecies: useQuickPet
          ? quickPetSpeciesController.text.trim()
          : null,
      quickPetNotes: useQuickPet ? quickPetNotesController.text.trim() : null,
      observations: observationsController.text.trim(),
    );

    setState(() => submitting = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al crear la solicitud")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nueva Solicitud")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Tipo de servicio
                  DropdownButtonFormField<String>(
                    value: serviceType,
                    decoration: InputDecoration(labelText: "Tipo de servicio"),
                    items: [
                      DropdownMenuItem(
                        value: "traslado",
                        child: Text("Traslado"),
                      ),
                      DropdownMenuItem(value: "paseo", child: Text("Paseo")),
                      DropdownMenuItem(
                        value: "veterinaria",
                        child: Text("Veterinaria"),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => serviceType = v ?? "traslado"),
                  ),
                  // Horario
                  DropdownButtonFormField<String>(
                    value: scheduleType,
                    decoration: InputDecoration(labelText: "Horario"),
                    items: [
                      DropdownMenuItem(
                        value: "immediate",
                        child: Text("Inmediato"),
                      ),
                      DropdownMenuItem(
                        value: "scheduled",
                        child: Text("Programado"),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => scheduleType = v ?? "immediate"),
                  ),
                  if (scheduleType == "scheduled")
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        scheduledDateTime == null
                            ? "Seleccionar fecha y hora"
                            : scheduledDateTime!.toLocal().toString(),
                      ),
                      trailing: Icon(Icons.calendar_today),
                      onTap: _pickDateTime,
                    ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: originController,
                    decoration: InputDecoration(
                      labelText: "Origen (Dirección)",
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Campo obligatorio";
                      if (!RegExp(r"^[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(v)) {
                        return "Solo letras, números y espacios";
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: destController,
                    decoration: InputDecoration(
                      labelText: "Destino (Dirección)",
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Campo obligatorio";
                      if (!RegExp(r"^[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(v)) {
                        return "Solo letras, números y espacios";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: useQuickPet,
                        onChanged: (v) =>
                            setState(() => useQuickPet = v ?? false),
                      ),
                      Text("Usar mascota rápida (sin guardarla)"),
                    ],
                  ),
                  if (!useQuickPet)
                    DropdownButtonFormField<int?>(
                      value: selectedPetId,
                      decoration: InputDecoration(
                        labelText: "Seleccionar mascota",
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text("Seleccionar..."),
                        ),
                        ...pets.map(
                          (p) => DropdownMenuItem<int?>(
                            value: p['id'],
                            child: Text("${p['name']} (${p['species'] ?? ''})"),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => selectedPetId = v),
                    )
                  else
                    Column(
                      children: [
                        TextFormField(
                          controller: quickPetNameController,
                          decoration: InputDecoration(
                            labelText: "Nombre mascota",
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return "Campo obligatorio";
                            if (!RegExp(r"^[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(v)) {
                              return "Solo letras, números y espacios";
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: quickPetSpeciesController,
                          decoration: InputDecoration(labelText: "Especie"),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]"),
                            ),
                          ],
                        ),
                        TextFormField(
                          controller: quickPetNotesController,
                          decoration: InputDecoration(labelText: "Notas"),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: observationsController,
                    decoration: InputDecoration(labelText: "Observaciones"),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: submitting ? null : _submit,
                    child: submitting
                        ? CircularProgressIndicator()
                        : Text("Confirmar Solicitud"),
                  ),
                ],
              ),
            ),
    );
  }
}
