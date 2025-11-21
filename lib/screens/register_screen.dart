import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api/api_service.dart';
import '../api/auth_service.dart';
import 'user_home.dart';
import 'guide_home.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();

  String _selectedRole = 'user';
  bool loading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final res = await ApiService.register(
      username: _userCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      password2: _pass2Ctrl.text,
      firstName: _firstCtrl.text.trim(),
      lastName: _lastCtrl.text.trim(),
      role: _selectedRole,
    );

    setState(() => loading = false);

    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error desconocido")),
      );
      return;
    }

    final tokens = (res['tokens'] ?? res['token']) ?? {};
    final access = tokens['access'];
    final refresh = tokens['refresh'];

    if (access != null && refresh != null) {
      await AuthService.saveTokens(access, refresh);

      FocusScope.of(context).unfocus();
      await Future.delayed(const Duration(milliseconds: 50));

      final me = await ApiService.getCurrentUser();
      final role = (me != null && me['profile'] != null) ? (me['profile']['role'] as String?) : null;

      if (!mounted) return;

      if (role == 'guide') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const GuideHome()),
          (_) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const UserHome()),
          (_) => false,
        );
      }
      return;
    }

    if (res.containsKey('error')) {
      final err = res['error'];
      String msg;
      if (err is Map) {
        final parts = <String>[];
        err.forEach((k, v) {
          parts.add("$k: ${v is List ? v.join(', ') : v.toString()}");
        });
        msg = parts.join("\n");
      } else {
        msg = err.toString();
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registro falló")),
    );
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro - Zoolito")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _userCtrl,
                decoration: const InputDecoration(labelText: "Usuario"),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ\s]"),
                  ),
                ],
                validator: (v) =>
                    v == null || v.trim().length < 3 ? "Al menos 3 caracteres" : null,
              ),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
                // Email se deja libre (necesita @ y .)
                validator: (v) =>
                    v != null && v.contains('@') ? null : "Email inválido",
              ),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(labelText: "Rol"),
                      items: const [
                        DropdownMenuItem(value: 'user', child: Text("Usuario")),
                        DropdownMenuItem(
                          value: 'guide',
                          child: Text("Guía / Conductor"),
                        ),
                      ],
                      onChanged: (v) => setState(() => _selectedRole = v ?? 'user'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _firstCtrl,
                decoration:
                    const InputDecoration(labelText: "Nombre (opcional)"),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]"),
                  ),
                ],
              ),
              TextFormField(
                controller: _lastCtrl,
                decoration:
                    const InputDecoration(labelText: "Apellido (opcional)"),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]"),
                  ),
                ],
              ),
              TextFormField(
                controller: _passCtrl,
                decoration: const InputDecoration(labelText: "Contraseña"),
                obscureText: true,
                // contraseña sin filtro (permitimos caracteres especiales)
                validator: (v) =>
                    v != null && v.length >= 6 ? null : "Min 6 caracteres",
              ),
              TextFormField(
                controller: _pass2Ctrl,
                decoration:
                    const InputDecoration(labelText: "Confirmar contraseña"),
                obscureText: true,
                validator: (v) =>
                    v == _passCtrl.text ? null : "No coincide",
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : _register,
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Registrarse"),
              ),
              const SizedBox(height: 12),
              TextButton(
                child: const Text("¿Ya tienes cuenta? Iniciar sesión"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
