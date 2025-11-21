import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'package:flutter/services.dart';

class EditRequestScreen extends StatefulWidget {
  final int requestId;
  EditRequestScreen({required this.requestId});

  @override
  _EditRequestScreenState createState() => _EditRequestScreenState();
}

class _EditRequestScreenState extends State<EditRequestScreen> {
  bool loading = true;
  bool submitting = false;

  // campos
  String serviceType = "traslado";
  String scheduleType = "immediate";
  DateTime? scheduledDateTime;
  final originController = TextEditingController();
  final destController = TextEditingController();
  int? selectedPetId;
  bool useQuickPet = false;
  final quickPetNameController = TextEditingController();
  final quickPetSpeciesController = TextEditingController();
  final quickPetNotesController = TextEditingController();
  final observationsController = TextEditingController();

  List<dynamic> pets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final req = await ApiService.getRequestDetail(widget.requestId);
    final userPets = await ApiService.fetchPets();
    if (req != null) {
      serviceType = req['service_type'] ?? serviceType;
      scheduleType = req['schedule_type'] ?? scheduleType;
      if (req['scheduled_datetime'] != null)
        scheduledDateTime = DateTime.parse(req['scheduled_datetime']).toLocal();
      originController.text = req['origin_text'] ?? '';
      destController.text = req['dest_text'] ?? '';
      observationsController.text = req['observations'] ?? '';
      if (req['pet'] != null) {
        selectedPetId = req['pet'];
        useQuickPet = false;
      } else if ((req['quick_pet_name'] ?? '') != '') {
        useQuickPet = true;
        quickPetNameController.text = req['quick_pet_name'] ?? '';
        quickPetSpeciesController.text = req['quick_pet_species'] ?? '';
        quickPetNotesController.text = req['quick_pet_notes'] ?? '';
      }
    }
    setState(() {
      pets = userPets;
      loading = false;
    });
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: scheduledDateTime ?? DateTime.now().add(Duration(hours: 1)),
      firstDate: DateTime.now().subtract(Duration(days: 1)),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(scheduledDateTime ?? DateTime.now()),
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

  Future<void> _save() async {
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

    final Map<String, dynamic> payload = {
      "service_type": serviceType,
      "schedule_type": scheduleType,
      "scheduled_datetime": scheduledDateTime != null
          ? scheduledDateTime!.toUtc().toIso8601String()
          : null,
      "origin_text": originController.text.trim(),
      "dest_text": destController.text.trim(),
      "observations": observationsController.text.trim(),
    };

    if (!useQuickPet) {
      payload["pet"] = selectedPetId;
      payload["quick_pet_name"] = "";
      payload["quick_pet_species"] = "";
      payload["quick_pet_notes"] = "";
    } else {
      payload["pet"] = null;
      payload["quick_pet_name"] = quickPetNameController.text.trim();
      payload["quick_pet_species"] = quickPetSpeciesController.text.trim();
      payload["quick_pet_notes"] = quickPetNotesController.text.trim();
    }

    final success = await ApiService.updateRequest(widget.requestId, payload);
    setState(() => submitting = false);

    if (success) {
      Navigator.pop(context, 'updated');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al actualizar solicitud")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Editar Solicitud")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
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
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: useQuickPet,
                        onChanged: (v) =>
                            setState(() => useQuickPet = v ?? false),
                      ),
                      Text("Usar mascota rápida"),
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
                  SizedBox(height: 12),
                  TextFormField(
                    controller: observationsController,
                    decoration: InputDecoration(labelText: "Observaciones"),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: submitting ? null : _save,
                    child: submitting
                        ? CircularProgressIndicator()
                        : Text("Guardar cambios"),
                  ),
                ],
              ),
            ),
    );
  }
}
