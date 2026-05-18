import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../stores/auth_store.dart';
import '../stores/theme_store.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, this.title = 'App de Rifas'});

  @override
  Widget build(BuildContext context) {
    final authStore = Provider.of<AuthStore>(context);

    return AppBar(
      title: Image.asset('assets/images/logo.png', height: 40),
      actions: [
        Consumer<ThemeStore>(
          builder: (context, themeStore, child) {
            IconData themeIcon = Icons.brightness_auto;
            if (themeStore.themeMode == ThemeMode.light) {
              themeIcon = Icons.light_mode;
            } else if (themeStore.themeMode == ThemeMode.dark) {
              themeIcon = Icons.dark_mode;
            }
            return IconButton(
              icon: Icon(themeIcon),
              tooltip: 'Alternar Tema',
              onPressed: themeStore.toggleTheme,
            );
          },
        ),
        Observer(
          builder: (_) {
            if (authStore.isAuthenticated) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (authStore.isAdmin)
                    IconButton(
                      icon: const Icon(Icons.admin_panel_settings),
                      tooltip: 'Painel Admin',
                      onPressed: () => context.push('/admin'),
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
                icon: const Icon(Icons.login),
                label: const Text('Entrar'),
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
