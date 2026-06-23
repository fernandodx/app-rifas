import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'register_screen.dart'; // Navigate back to register/login screen after logout

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authService.signOut();
              // After signing out, replace the current screen with the RegisterScreen
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const RegisterScreen(),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<User?>(
        stream: authService.user,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // While waiting for the user state, show a loading spinner
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // If an error occurs, show an error message
            return const Center(child: Text('Something went wrong.'));
          }
          if (snapshot.hasData) {
            // If the user is logged in, show their details
            final user = snapshot.data!;
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    user.displayName != null && user.displayName!.isNotEmpty
                        ? 'Welcome, ${user.displayName}!'
                        : 'Welcome!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (user.photoURL != null)
                    CircleAvatar(
                      backgroundImage: NetworkImage(user.photoURL!),
                      radius: 50,
                    ),
                  const SizedBox(height: 20),
                  const Text('You have successfully signed in.'),
                ],
              ),
            );
          }
          // If the user is logged out (no data), show a message
          // Although in this flow, they'd be redirected.
          return const Center(child: Text('You are not signed in.'));
        },
      ),
    );
  }
}
