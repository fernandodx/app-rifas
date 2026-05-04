import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import '../stores/auth_store.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final authStore = Provider.of<AuthStore>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Observer(
          builder: (_) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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
                      await authStore.signInWithEmail(
                        emailController.text,
                        passwordController.text,
                      );
                      if (context.mounted && authStore.isAuthenticated) {
                        context.go('/');
                      }
                    },
                    child: const Text('Login'),
                  ),
                const SizedBox(height: 10),
                if (!authStore.isLoading)
                  ElevatedButton(
                    onPressed: () async {
                      await authStore.signInWithGoogle();
                      if (context.mounted && authStore.isAuthenticated) {
                        context.go('/');
                      }
                    },
                    child: const Text('Login com Google'),
                  ),
                TextButton(
                  onPressed: () => context.push('/register'),
                  child: const Text('Não tem conta? Registre-se'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
