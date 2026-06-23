import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/raffle.dart';
import '../stores/auth_store.dart';
import '../views/home_screen.dart';
import '../views/login_screen.dart';
import '../views/register_screen.dart';
import '../views/admin_panel.dart';
import '../views/raffle_details_screen.dart';
import '../views/checkout_screen.dart';
import '../views/profile_screen.dart';
import '../views/ranking_screen.dart';
import '../views/promoter_config_screen.dart';
import '../views/winner_view.dart';
import '../views/edit_raffle_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: '/register',
      builder: (BuildContext context, GoRouterState state) {
        return const RegisterScreen();
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (BuildContext context, GoRouterState state) {
        final authStore = Provider.of<AuthStore>(context, listen: false);
        if (!authStore.isAuthenticated) return const HomeScreen();
        return const ProfileScreen();
      },
    ),
    GoRoute(
      path: '/admin',
      builder: (BuildContext context, GoRouterState state) {
        final authStore = Provider.of<AuthStore>(context, listen: false);
        if (!authStore.isAdmin) return const HomeScreen();
        return const AdminPanel();
      },
    ),
    GoRoute(
      path: '/raffle/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return RaffleDetailsScreen(raffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => RaffleDetailsScreen(raffle: raffle),
        );
      },
    ),
    GoRoute(
      path: '/admin/promoters/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final authStore = Provider.of<AuthStore>(context, listen: false);
        if (!authStore.isAdmin) return const HomeScreen();

        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return PromoterConfigScreen(initialRaffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => PromoterConfigScreen(initialRaffle: raffle),
        );
      },
    ),
    GoRoute(
      path: '/admin/edit-raffle/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final authStore = Provider.of<AuthStore>(context, listen: false);
        if (!authStore.isAdmin) return const HomeScreen();

        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return EditRaffleScreen(raffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => EditRaffleScreen(raffle: raffle),
        );
      },
    ),
    GoRoute(
      path: '/checkout/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return CheckoutScreen(raffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => CheckoutScreen(raffle: raffle),
        );
      },
    ),
    GoRoute(
      path: '/ranking/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return RankingScreen(raffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => RankingScreen(raffle: raffle),
        );
      },
    ),
    GoRoute(
      path: '/winner/:idOrSlug',
      builder: (BuildContext context, GoRouterState state) {
        final idOrSlug = state.pathParameters['idOrSlug']!;
        final raffle = state.extra as Raffle?;
        if (raffle != null) return WinnerView(raffle: raffle);

        return RaffleLoader(
          idOrSlug: idOrSlug,
          builder: (raffle) => WinnerView(raffle: raffle),
        );
      },
    ),
  ],
);

class RaffleLoader extends StatelessWidget {
  final String idOrSlug;
  final Widget Function(Raffle) builder;

  const RaffleLoader({
    super.key,
    required this.idOrSlug,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(
      context,
      listen: false,
    );

    return FutureBuilder<Raffle?>(
      future: firebaseService.getRaffleBySlug(idOrSlug),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return builder(snapshot.data!);
        }

        // Try by ID if slug not found
        return FutureBuilder<Raffle?>(
          future: firebaseService.getRaffleById(idOrSlug),
          builder: (context, snapshotId) {
            if (snapshotId.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshotId.hasData && snapshotId.data != null) {
              return builder(snapshotId.data!);
            }

            return Scaffold(
              appBar: AppBar(title: const Text('Não encontrada')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Rifa não encontrada!',
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Voltar para o início'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
