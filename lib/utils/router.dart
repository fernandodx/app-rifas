import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
      path: '/raffle/:id',
      builder: (BuildContext context, GoRouterState state) {
        final raffle = state.extra as Raffle?;
        if (raffle == null) {
          return const HomeScreen();
        }
        return RaffleDetailsScreen(raffle: raffle);
      },
    ),
    GoRoute(
      path: '/checkout/:id',
      builder: (BuildContext context, GoRouterState state) {
        final raffle = state.extra as Raffle?;
        if (raffle == null) {
          return const HomeScreen();
        }
        return CheckoutScreen(raffle: raffle);
      },
    ),
    GoRoute(
      path: '/ranking/:id',
      builder: (BuildContext context, GoRouterState state) {
        final raffle = state.extra as Raffle?;
        if (raffle == null) {
          return const HomeScreen();
        }
        return RankingScreen(raffle: raffle);
      },
    ),
  ],
);
