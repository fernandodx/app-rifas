import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import '../stores/auth_store.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final authStore = Provider.of<AuthStore>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Observer(
          builder: (_) {
            return SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Image.asset('assets/images/logo.png', height: 100),
                  const SizedBox(height: 24),
                  Text(
                    'Criar Nova Conta',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (authStore.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        authStore.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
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
                  if (authStore.isLoading)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton(
                      onPressed: () async {
                        await authStore.registerWithEmail(
                          emailController.text,
                          passwordController.text,
                        );
                        if (context.mounted && authStore.isAuthenticated) {
                          context.go('/');
                        }
                      },
                      child: const Text('Registrar'),
                    ),
                  const SizedBox(height: 20),
                  if (!authStore.isLoading)
                    ElevatedButton.icon(
                      icon: const Icon(
                        Icons.g_mobiledata,
                      ), // Replace with a proper Google icon later
                      onPressed: () async {
                        await authStore.signInWithGoogle();
                        if (context.mounted && authStore.isAuthenticated) {
                          context.go('/');
                        }
                      },
                      label: const Text('Entrar com Google'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
