import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:provider/provider.dart';
import '../services/pocketbase_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    if (_pass.text != _pass2.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Las contraseñas no coinciden')));
      return;
    }

    setState(() => _loading = true);
    try {
      final pb = Provider.of<PocketBaseService>(context, listen: false).instance;

      await pb.collection('users').create(body: {
        "email": _email.text.trim(),
        "password": _pass.text,
        "passwordConfirm": _pass2.text,
        "emailVisibility": true,
        "role": "client",   // ← todos los nuevos son clientes
      });

      // Login automático después de registrarse
      await pb.collection('users').authWithPassword(_email.text.trim(), _pass.text);
      Navigator.pushReplacementNamed(context, '/home');
    } on ClientException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.response['message']?.toString() ?? 'Error al registrarse')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrarse')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Contraseña')),
            TextField(controller: _pass2, obscureText: true, decoration: const InputDecoration(labelText: 'Repite contraseña')),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _register, child: const Text('Crear cuenta')),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('¿Ya tienes cuenta? Inicia sesión'),
            ),
          ],
        ),
      ),
    );
  }
}