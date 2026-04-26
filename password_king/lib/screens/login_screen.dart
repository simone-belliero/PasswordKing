import 'package:flutter/material.dart';
import 'account_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _passwordController = TextEditingController();
  String? _error;

  // Password master di default (puoi cambiarla dopo)
  static const String _masterPassword = "12345"; // ← Cambiala in produzione!

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "PASSWORD KING",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 8),
              const Text("v6", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password Master",
                  border: const OutlineInputBorder(),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 20),
              
              ElevatedButton(
                onPressed: () {
                  if (_passwordController.text == _masterPassword) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AccountListScreen()),
                    );
                  } else {
                    setState(() => _error = "Password errata");
                  }
                },
                child: const Text("LOGIN"),
              ),
              
              TextButton(
                onPressed: () {
                  // Qui puoi aggiungere reset password in futuro
                },
                child: const Text("Reset Password"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}