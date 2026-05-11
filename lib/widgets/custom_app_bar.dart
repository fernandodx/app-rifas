import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../stores/auth_store.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, this.title = 'App de Rifas'});

  @override
  Widget build(BuildContext context) {
    final authStore = Provider.of<AuthStore>(context);

    return AppBar(
      title: Row(
        children: [
          Image.asset('assets/images/logo.png', height: 40),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
      actions: [
        Observer(
          builder: (_) {
            if (authStore.isAuthenticated) {
              return Row(
                children: [
                  if (authStore.isAdmin)
                    IconButton(
                      icon: const Icon(Icons.admin_panel_settings),
                      tooltip: 'Painel Admin',
                      onPressed: () => context.push('/admin'),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Center(
                      child: Text(
                        authStore.appUser?.nome.isNotEmpty == true 
                            ? authStore.appUser!.nome 
                            : authStore.appUser?.email ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.person),
                    tooltip: 'Perfil',
                    onPressed: () => context.push('/profile'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Sair',
                    onPressed: () {
                      authStore.signOut();
                      context.go('/');
                    },
                  ),
                ],
              );
            } else {
              return TextButton.icon(
                icon: const Icon(Icons.login, color: Colors.white),
                label: const Text('Entrar', style: TextStyle(color: Colors.white)),
                onPressed: () => context.push('/login'),
              );
            }
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
