// lib/screens/rating_screen.dart
import 'package:flutter/material.dart';
import '../api/api_service.dart';

class RatingScreen extends StatefulWidget {
  final int requestId;
  final String title; // opcional para mostrar info básica
  RatingScreen({required this.requestId, this.title = "Calificar servicio"});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _stars = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    final ok = await ApiService.submitRating(widget.requestId, _stars, _commentCtrl.text.trim());
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("¡Gracias por tu calificación!")));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No se pudo guardar la calificación")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("¿Cómo fue tu experiencia?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final idx = i + 1;
                final selected = _stars >= idx;
                return IconButton(
                  icon: Icon(selected ? Icons.star : Icons.star_border),
                  onPressed: () => setState(() => _stars = idx),
                );
              }),
            ),
            TextField(
              controller: _commentCtrl,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(labelText: "Comentario (opcional)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading ? CircularProgressIndicator() : Text("Enviar calificación"),
            )
          ],
        ),
      ),
    );
  }
}
