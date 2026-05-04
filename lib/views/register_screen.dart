import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await authService.createUserWithEmail(
                  emailController.text,
                  passwordController.text,
                );
                if (context.mounted) {
                  Navigator.pop(context); // Go back to login or home
                }
              },
              child: const Text('Registrar'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.g_mobiledata), // Replace with a proper Google icon later
              onPressed: () async {
                await authService.signInWithGoogle();
                 if (context.mounted) {
                  Navigator.pop(context); // Go back to login or home
                }
              },
              label: const Text('Entrar com Google'),
            ),
          ],
        ),
      ),
    );
  }
}
